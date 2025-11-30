#!/bin/bash

REGION="us-east-1"
CLUSTER_NAME="express-mode-cluster"
SERVICE_NAME="express-mode-service"

echo "=== Testing ECS Express Mode Capabilities ==="

# Test 1: Service Status
echo "1. Checking service status..."
aws ecs describe-services --cluster $CLUSTER_NAME --services $SERVICE_NAME --region $REGION --query 'services[0].{Status:status,RunningCount:runningCount,DesiredCount:desiredCount}'

# Test 2: Task Details
echo "2. Getting task details..."
TASK_ARN=$(aws ecs list-tasks --cluster $CLUSTER_NAME --service-name $SERVICE_NAME --region $REGION --query 'taskArns[0]' --output text)
if [ "$TASK_ARN" != "None" ]; then
  aws ecs describe-tasks --cluster $CLUSTER_NAME --tasks $TASK_ARN --region $REGION --query 'tasks[0].{LaunchType:launchType,PlatformVersion:platformVersion,Connectivity:connectivity}'
fi

# Test 3: Auto Scaling Configuration
echo "3. Checking auto scaling..."
aws application-autoscaling describe-scalable-targets --service-namespace ecs --resource-ids service/$CLUSTER_NAME/$SERVICE_NAME --region $REGION

# Test 4: Network Configuration
echo "4. Network configuration..."
if [ "$TASK_ARN" != "None" ]; then
  aws ecs describe-tasks --cluster $CLUSTER_NAME --tasks $TASK_ARN --region $REGION --query 'tasks[0].attachments[0].details'
fi

# Test 5: Service Events
echo "5. Recent service events..."
aws ecs describe-services --cluster $CLUSTER_NAME --services $SERVICE_NAME --region $REGION --query 'services[0].events[:5]'

echo "Express Mode testing complete!"
