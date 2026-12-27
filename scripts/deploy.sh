#!/usr/bin/env bash
# Create or update the stack. Uses LabRole only, so no IAM capabilities are needed.
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1
cd "$(dirname "$0")/.."
aws cloudformation deploy --stack-name event-audit-phase1 \
  --template-file infra/template.yaml \
  --tags Project=event-archive-replay Owner=24110167-24110223
aws cloudformation describe-stack-resources --stack-name event-audit-phase1 \
  --query 'StackResources[].[LogicalResourceId,ResourceType,ResourceStatus]' --output table
date -u
