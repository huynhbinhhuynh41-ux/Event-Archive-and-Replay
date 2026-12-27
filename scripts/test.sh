#!/usr/bin/env bash
# End-to-end test: publish 10 events -> S3 -> Athena -> archive -> replay -> consumer (about 13 minutes).
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1
HERE=$(cd "$(dirname "$0")" && pwd)
ARCHIVE_WAIT=${ARCHIVE_WAIT:-660}   # AWS recommends waiting 10 minutes before replaying
RUN=RUN$(date -u +%m%d%H%M%S)       # makes the order ids of this run unique
ACC=$(aws sts get-caller-identity --query Account --output text)
echo "== Account $ACC  Region $AWS_DEFAULT_REGION  $(date -u +%FT%TZ)  run $RUN"

echo "== 1. Publish 10 events to audit-bus"
START=$(date -u +%FT%TZ); DAY=${START%T*}
ENTRIES=$(python3 -c '
import json, sys
run, out = sys.argv[1], []
for i in range(1, 6):
    oid = f"{run}-{i}"
    for src, typ, d in (("shop.orders", "OrderCreated", {"orderId": oid, "amount": i * 100, "customer": f"C{i}"}),
                        ("shop.payments", "PaymentCaptured", {"orderId": oid, "status": "CAPTURED"})):
        out.append({"EventBusName": "audit-bus", "Source": src, "DetailType": typ, "Detail": json.dumps(d)})
print(json.dumps(out))' "$RUN")
FAILED=$(aws events put-events --entries "$ENTRIES" --query FailedEntryCount --output text)
echo "   failed entries: $FAILED"; [ "$FAILED" = 0 ]
sleep 2; END=$(date -u +%FT%TZ)
echo "   window: $START .. $END"

echo "== 2. Wait ${ARCHIVE_WAIT}s for Firehose (60s buffer) and the archive"
sleep "$ARCHIVE_WAIT"

echo "== 3. Athena: events of this run stored in S3"
QID=$(aws athena start-query-execution --work-group audit-wg \
  --query-string "SELECT source, detail_type, count(*) AS n FROM audit_db.events WHERE dt >= '$DAY' AND detail LIKE '%$RUN%' GROUP BY 1,2 ORDER BY 1" \
  --query QueryExecutionId --output text)
S=QUEUED
for _ in $(seq 1 30); do
  S=$(aws athena get-query-execution --query-execution-id "$QID" --query QueryExecution.Status.State --output text)
  case $S in SUCCEEDED|FAILED|CANCELLED) break;; esac; sleep 2
done
echo "   state: $S"; [ "$S" = SUCCEEDED ]
aws athena get-query-results --query-execution-id "$QID" --query 'ResultSet.Rows[].Data[].VarCharValue' --output text

echo "== 4. Replay the window into the consumer"
bash "$HERE/replay.sh" "$START" "$END" 10
