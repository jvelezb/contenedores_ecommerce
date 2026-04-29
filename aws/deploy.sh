#!/usr/bin/env bash
# ============================================
# Helper script for deploying to AWS ECS
# ============================================
# Usage: ./aws/deploy.sh <region> <account-id>

set -euo pipefail

REGION="${1:?Usage: deploy.sh <region> <account-id>}"
ACCOUNT_ID="${2:?Usage: deploy.sh <region> <account-id>}"
ECR_URI="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"

echo "==> Authenticating with ECR..."
aws ecr get-login-password --region "$REGION" | \
  docker login --username AWS --password-stdin "$ECR_URI"

echo "==> Building production images..."
docker build -t "$ECR_URI/workshop/backend:latest" -f backend/Dockerfile.prod backend/
docker build -t "$ECR_URI/workshop/frontend:latest" frontend/

echo "==> Pushing images to ECR..."
docker push "$ECR_URI/workshop/backend:latest"
docker push "$ECR_URI/workshop/frontend:latest"

echo "==> Updating ECS services..."
aws ecs update-service \
  --cluster workshop-cluster \
  --service backend-service \
  --force-new-deployment \
  --region "$REGION"

aws ecs update-service \
  --cluster workshop-cluster \
  --service frontend-service \
  --force-new-deployment \
  --region "$REGION"

echo "==> Deployment triggered. Monitor at:"
echo "    https://${REGION}.console.aws.amazon.com/ecs/v2/clusters/workshop-cluster/services"
