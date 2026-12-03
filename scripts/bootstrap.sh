
#!/usr/bin/env bash

set -euo pipefail

AWS_REGION="ap-southeast-2"

STACK_NAME="secure-static-site-oidc"

PROJECT_NAME="secure-static-site"

ENVIRONMENT="dev"

GITHUB_OWNER="prtkcse"

GITHUB_REPOSITORY="secureflow-platform-spring-security-jwt"

GITHUB_SUBJECT="repo:${GITHUB_OWNER}/${GITHUB_REPOSITORY}:ref:refs/heads/main"

echo "Bootstrapping GitHub OIDC authentication..."

aws cloudformation deploy \
  --template-file infrastructure/oidc-bootstrap.yml \
  --stack-name "$STACK_NAME" \
  --parameter-overrides \
    GitHubSubject="$GITHUB_SUBJECT" \
    ProjectName="$PROJECT_NAME" \
    Environment="$ENVIRONMENT" \
  --capabilities CAPABILITY_NAMED_IAM \
  --region "$AWS_REGION"

ROLE_ARN=$(aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$AWS_REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='DeploymentRoleArn'].OutputValue" \
  --output text)

echo ""
echo "OIDC bootstrap completed."
echo "Deployment role ARN:"
echo "$ROLE_ARN"
echo ""
echo "Add this ARN as AWS_DEPLOYMENT_ROLE_ARN in GitHub."
