
#!/usr/bin/env bash

set -euo pipefail

AWS_REGION="ap-southeast-2"

STACK_NAME="secure-static-site-dev"

PROJECT_NAME="securstatic"

ENVIRONMENT="dev"

echo "Deploying CloudFormation infrastructure..."

aws cloudformation deploy \
  --template-file infrastructure/infrastructure.yml \
  --stack-name "$STACK_NAME" \
  --parameter-overrides \
    ProjectName="$PROJECT_NAME" \
    Environment="$ENVIRONMENT" \
  --region "$AWS_REGION" \
  --no-fail-on-empty-changeset

BUCKET_NAME=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$AWS_REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='WebsiteBucketName'].OutputValue" \
  --output text)

DISTRIBUTION_ID=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$AWS_REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='CloudFrontDistributionId'].OutputValue" \
  --output text)

echo "Uploading website..."

aws s3 sync website/ "s3://${BUCKET_NAME}/" \
  --delete \
  --cache-control "public,max-age=3600" \
  --region "$AWS_REGION"

echo "Creating CloudFront invalidation..."

aws cloudfront create-invalidation \
  --distribution-id "$DISTRIBUTION_ID" \
  --paths "/*"

echo "Deployment completed."
