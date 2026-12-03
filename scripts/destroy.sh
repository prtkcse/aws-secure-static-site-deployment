
#!/usr/bin/env bash

set -euo pipefail

AWS_REGION="ap-southeast-2"

STACK_NAME="secure-static-site-dev"

BUCKET_NAME=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$AWS_REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='WebsiteBucketName'].OutputValue" \
  --output text)

echo "WARNING: This will remove the website infrastructure."
echo "S3 bucket: $BUCKET_NAME"

read -r -p "Type DELETE to continue: " CONFIRMATION

if [[ "$CONFIRMATION" != "DELETE" ]]; then
  echo "Deletion cancelled."
  exit 0
fi

echo "Deleting website objects..."

aws s3 rm "s3://${BUCKET_NAME}/" --recursive \
  --region "$AWS_REGION"

echo "Deleting CloudFormation stack..."

aws cloudformation delete-stack \
  --stack-name "$STACK_NAME" \
  --region "$AWS_REGION"

aws cloudformation wait stack-delete-complete \
  --stack-name "$STACK_NAME" \
  --region "$AWS_REGION"

echo "Website infrastructure deletion completed."
echo "The retained S3 bucket may still exist."
