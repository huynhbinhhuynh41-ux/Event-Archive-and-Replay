#!/usr/bin/env bash
# Make the producer Lambda fail for real, then wait until its alarm goes to ALARM (SNS sends the email).
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1
state() { aws cloudwatch describe-alarms --alarm-names audit-producer-errors --query 'MetricAlarms[0].StateValue' --output text; }
echo "== Account $(aws sts get-caller-identity --query Account --output text)  $(date -u +%FT%TZ)"
echo "   state before: $(state)"
aws lambda invoke --function-name audit-order-producer --cli-binary-format raw-in-base64-out \
  --payload '{"fail": true}' /dev/stdout
echo
S=
for _ in $(seq 1 30); do S=$(state); [ "$S" = ALARM ] && break; sleep "${POLL:-10}"; done
echo "   $(date -u +%FT%TZ) state after: $S"
aws cloudwatch describe-alarm-history --alarm-name audit-producer-errors --history-item-type Action \
  --max-items 3 --query 'AlarmHistoryItems[].[Timestamp,HistorySummary]' --output table
if [ "$S" = ALARM ]; then echo "== PASS (check the inbox for the SNS email)"; else echo "== FAIL"; exit 1; fi
