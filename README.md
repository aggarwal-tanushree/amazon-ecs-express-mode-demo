# ECS Express Mode Demo - Complete Beginner's Guide

## What is ECS Express Mode?
Amazon ECS Express Mode is a simplified way to run containerized applications without managing servers. It automatically handles scaling, networking, and infrastructure.

## Prerequisites

### 1. Install Required Tools
```bash
# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Install Docker
sudo apt update
sudo apt install docker.io
sudo usermod -aG docker $USER
```

### 2. Configure AWS Credentials
```bash
aws configure
```
Enter your:
- AWS Access Key ID
- AWS Secret Access Key  
- Default region (e.g., us-east-1)
- Output format (json)

### 3. Get Your VPC Information
```bash
# Find your default VPC
aws ec2 describe-vpcs --filters "Name=is-default,Values=true" --query 'Vpcs[0].VpcId' --output text

# Find subnets in your VPC (replace vpc-xxxxx with your VPC ID)
aws ec2 describe-subnets --filters "Name=vpc-id,Values=vpc-xxxxx" --query 'Subnets[0].SubnetId' --output text

# Find default security group
aws ec2 describe-security-groups --filters "Name=vpc-id,Values=vpc-xxxxx" "Name=group-name,Values=default" --query 'SecurityGroups[0].GroupId' --output text
```

## Setup Steps

### Step 1: Update Configuration
Edit `deploy.sh` and replace:
- `subnet-xxxxxx` with your actual subnet ID
- `sg-xxxxxx` with your actual security group ID

### Step 2: Deploy the Application
```bash
./deploy.sh
```

This will:
- Create a container registry
- Build and upload your app
- Create an ECS cluster
- Start your service

### Step 3: Test the Deployment
```bash
./test-express-mode.sh
```

### Step 4: Find Your Application URL
```bash
# Get task details to find public IP
aws ecs describe-tasks --cluster express-mode-cluster --tasks $(aws ecs list-tasks --cluster express-mode-cluster --service-name express-mode-service --query 'taskArns[0]' --output text) --query 'tasks[0].attachments[0].details[?name==`networkInterfaceId`].value' --output text

# Get public IP (replace eni-xxxxx with the network interface ID from above)
aws ec2 describe-network-interfaces --network-interface-ids eni-xxxxx --query 'NetworkInterfaces[0].Association.PublicIp' --output text
```

Visit `http://YOUR-PUBLIC-IP:3000` in your browser.

### Step 5: Clean Up Resources
```bash
./cleanup.sh
```

## What Each File Does

- `app.js` - Simple web server that responds with JSON
- `Dockerfile` - Instructions to package the app in a container
- `task-definition.json` - Tells ECS how to run your container
- `deploy.sh` - Automates the entire deployment process
- `test-express-mode.sh` - Checks if everything is working
- `cleanup.sh` - Removes all created resources

