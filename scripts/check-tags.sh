#!/usr/bin/env bash
# List everything tagged with this project. Expected: 17 of the 24 stack resources + the stack itself = 18.
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1
aws sts get-caller-identity --query Account --output text
date -u
aws resourcegroupstaggingapi get-resources --tag-filters Key=Project,Values=event-archive-replay \
  --query 'ResourceTagMappingList[].ResourceARN' --output json | python3 -c '
import json, sys
arns = sorted(json.load(sys.stdin))
stack = [a for a in arns if ":cloudformation:" in a]
print("\n".join(arns))
print(f"Tagged: {len(arns)} = {len(arns) - len(stack)} stack resources + {len(stack)} CloudFormation stack")'
