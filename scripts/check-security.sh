#!/usr/bin/env bash
# Show the security settings of the audit bucket and prove that plain HTTP is rejected.
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1
ACC=$(aws sts get-caller-identity --query Account --output text)
BUCKET=audit-events-$ACC-us-east-1
echo "== Account $ACC  $(date -u +%FT%TZ)  $BUCKET"
aws s3api get-public-access-block --bucket "$BUCKET" --output table
aws s3api get-bucket-encryption --bucket "$BUCKET" \
  --query 'ServerSideEncryptionConfiguration.Rules[].ApplyServerSideEncryptionByDefault.SSEAlgorithm' --output text
aws s3api get-bucket-versioning --bucket "$BUCKET" --query Status --output text
aws s3api get-bucket-policy --bucket "$BUCKET" --query Policy --output text | python3 -m json.tool
echo "== HTTPS request (must succeed)"
aws s3api list-objects-v2 --bucket "$BUCKET" --max-keys 1 --query KeyCount --output text
echo "== HTTP request (must be denied)"
if OUT=$(aws s3api list-objects-v2 --bucket "$BUCKET" --max-keys 1 --endpoint-url http://s3.us-east-1.amazonaws.com 2>&1); then
  echo "== FAIL: HTTP was accepted"; exit 1
elif grep -q AccessDenied <<<"$OUT"; then
  echo "$OUT"; echo "== PASS: HTTP denied"
else
  echo "$OUT"; echo "== FAIL: unexpected error"; exit 1
fi
