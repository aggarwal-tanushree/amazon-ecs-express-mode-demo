#!/bin/bash

REGION="us-east-1"
CLUSTER_NAME="express-mode-cluster"
SERVICE_NAME="express-mode-service"
REPO_NAME="express-mode-test"

echo "=== Cleaning up ECS Express Mode resources ==="

# Delete service
echo "Deleting service..."
aws ecs update-service --cluster $CLUSTER_NAME --service $SERVICE_NAME --desired-count 0 --region $REGION
aws ecs delete-service --cluster $CLUSTER_NAME --service $SERVICE_NAME --region $REGION

# Delete cluster
echo "Deleting cluster..."
aws ecs delete-cluster --cluster $CLUSTER_NAME --region $REGION

# Delete ECR repository
echo "Deleting ECR repository..."
aws ecr delete-repository --repository-name $REPO_NAME --force --region $REGION

echo "Cleanup complete!"
