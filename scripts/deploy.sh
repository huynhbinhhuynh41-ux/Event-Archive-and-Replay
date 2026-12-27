#!/usr/bin/env bash
# Create or update the stack. Uses LabRole only, so no IAM capabilities are needed.
# Optional: PRODUCER_STATE=ENABLED|DISABLED, ALARM_EMAIL=you@example.com. When omitted, the stack keeps its current value.
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1
cd "$(dirname "$0")/.."
PARAMS=()
[ -z "${PRODUCER_STATE:-}" ] || PARAMS+=("ProducerState=$PRODUCER_STATE")
[ -z "${ALARM_EMAIL:-}" ] || PARAMS+=("AlarmEmail=$ALARM_EMAIL")
aws cloudformation deploy --stack-name event-audit-phase1 \
  --template-file infra/template.yaml --no-fail-on-empty-changeset \
  ${PARAMS[@]+--parameter-overrides "${PARAMS[@]}"} \
  --tags Project=event-archive-replay Owner=24110167-24110223
aws cloudformation describe-stack-resources --stack-name event-audit-phase1 \
  --query 'StackResources[].[LogicalResourceId,ResourceType,ResourceStatus]' --output table
aws sts get-caller-identity --query Account --output text
date -u
