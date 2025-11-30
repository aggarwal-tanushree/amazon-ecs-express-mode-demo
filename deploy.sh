#!/bin/bash

# Configuration
REGION="us-east-1"
CLUSTER_NAME="express-mode-cluster"
SERVICE_NAME="express-mode-service"
REPO_NAME="express-mode-test"

echo "=== ECS Express Mode Deployment ==="

# Get account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "Account ID: $ACCOUNT_ID"

# Create ECR repository
echo "Creating ECR repository..."
aws ecr create-repository --repository-name $REPO_NAME --region $REGION 2>/dev/null || echo "Repository already exists"

# Build and push Docker image
echo "Building Docker image..."
docker build -t $REPO_NAME .

echo "Pushing to ECR..."
aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com
docker tag $REPO_NAME:latest $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/$REPO_NAME:latest
docker push $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/$REPO_NAME:latest

# Update task definition with actual values
sed -i "s/<account-id>/$ACCOUNT_ID/g" task-definition.json
sed -i "s/<region>/$REGION/g" task-definition.json

# Create CloudWatch log group
aws logs create-log-group --log-group-name "/ecs/express-mode-test" --region $REGION 2>/dev/null || echo "Log group already exists"

# Register task definition
echo "Registering task definition..."
aws ecs register-task-definition --cli-input-json file://task-definition.json --region $REGION

# Create cluster (Express Mode)
echo "Creating ECS cluster with Express Mode..."
aws ecs create-cluster --cluster-name $CLUSTER_NAME --configuration executeCommandConfiguration='{logging=OVERRIDE,logConfiguration={cloudWatchLogGroupName="/aws/ecs/express-mode",cloudWatchEncryptionEnabled=false}}' --region $REGION

# Create service with Express Mode
echo "Creating Express Mode service..."
aws ecs create-service \
  --cluster $CLUSTER_NAME \
  --service-name $SERVICE_NAME \
  --task-definition express-mode-test \
  --desired-count 1 \
  --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[subnet-07cc91638c20d3abc],securityGroups=[sg-0896f279959a7bed1],assignPublicIp=ENABLED}" \
  --region $REGION

echo "Deployment initiated. Check AWS Console for service status."
