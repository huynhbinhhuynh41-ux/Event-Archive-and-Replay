#!/usr/bin/env bash
# Replay a time window from the archive and count the events the consumer Lambda received.
# Usage: ./replay.sh START END EXPECTED     (times in UTC, e.g. 2026-12-18T13:37:44Z)
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1
START=$1; END=$2; EXPECTED=$3
ACC=$(aws sts get-caller-identity --query Account --output text)
EV=arn:aws:events:us-east-1:$ACC
REPLAY=replay-$(date -u +%Y%m%d-%H%M%S)
SINCE=$(( $(date +%s) * 1000 ))
echo "== Account $ACC  $(date -u +%FT%TZ)  $REPLAY  window $START .. $END"

aws events describe-archive --archive-name audit-archive \
  --query '{State:State,EventCount:EventCount,SizeBytes:SizeBytes}' --output table
echo "   (EventCount can lag by up to 24 hours, so it is shown for information only)"

aws events start-replay --replay-name "$REPLAY" \
  --event-source-arn "$EV:archive/audit-archive" \
  --event-start-time "$START" --event-end-time "$END" \
  --destination "{\"Arn\":\"$EV:event-bus/audit-bus\",\"FilterArns\":[\"$EV:rule/audit-bus/audit-replayed-events-to-consumer\"]}" \
  --query State --output text
STATE=STARTING
for _ in $(seq 1 60); do
  STATE=$(aws events describe-replay --replay-name "$REPLAY" --query State --output text)
  case $STATE in COMPLETED|FAILED|CANCELLED) break;; esac
  sleep "${POLL:-10}"
done
echo "   replay state: $STATE"

# Count DISTINCT event ids logged for this replay. JSON output is used on purpose:
# with --output text the CLI applies length(events) to each page and prints one number per page.
count() {
  aws logs filter-log-events --log-group-name /aws/lambda/audit-replay-consumer \
    --start-time "$SINCE" --filter-pattern "\"$REPLAY\"" --query 'events[].message' --output json |
    python3 -c 'import json, sys; print(len({json.loads(m)["id"] for m in json.load(sys.stdin) or []}))'
}
N=0
for _ in $(seq 1 12); do
  N=$(count); [ "$N" -ge "$EXPECTED" ] && break; sleep "${POLL:-10}"
done
echo "   distinct replayed events received by consumer: $N / $EXPECTED"
if [ "$STATE" = COMPLETED ] && [ "$N" -eq "$EXPECTED" ]; then echo "== PASS"; else echo "== FAIL"; exit 1; fi
