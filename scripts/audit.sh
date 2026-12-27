#!/usr/bin/env bash
# Run every query in audit.sql in the audit-wg workgroup and print the results.
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1
cd "$(dirname "$0")"
echo "== Account $(aws sts get-caller-identity --query Account --output text)  $(date -u +%FT%TZ)"
python3 - <<'PY'
import json, subprocess, sys, time

def aws(*args):
    out = subprocess.run(["aws", *args, "--output", "json"], capture_output=True, text=True)
    if out.returncode:
        sys.exit(out.stderr)
    return json.loads(out.stdout)

for block in open("audit.sql", encoding="utf-8").read().split(";"):
    lines = block.strip().splitlines()
    sql = "\n".join(l for l in lines if not l.startswith("--")).strip()
    if not sql:
        continue
    title = [l[3:] for l in lines if l.startswith("--")][-1]
    qid = aws("athena", "start-query-execution", "--work-group", "audit-wg", "--query-string", sql)["QueryExecutionId"]
    while True:
        q = aws("athena", "get-query-execution", "--query-execution-id", qid)["QueryExecution"]
        if q["Status"]["State"] in ("SUCCEEDED", "FAILED", "CANCELLED"):
            break
        time.sleep(1)
    print(f"\n== {title}")
    if q["Status"]["State"] != "SUCCEEDED":
        sys.exit(q["Status"].get("StateChangeReason", q["Status"]["State"]))
    rows = aws("athena", "get-query-results", "--query-execution-id", qid, "--max-items", "15")["ResultSet"]["Rows"]
    for row in rows:
        print(" | ".join(c.get("VarCharValue", "") for c in row["Data"]))
    print(f"({len(rows) - 1} rows shown, {q['Statistics']['DataScannedInBytes']} bytes scanned)")
PY
