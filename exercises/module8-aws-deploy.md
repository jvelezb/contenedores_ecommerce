# Module 8: Deploying to AWS

## Objective
Deploy the 3-tier application to AWS using Amazon ECS with Fargate.

---

## Architecture on AWS

```
                    ┌──────────────────────────────────────────┐
                    │              AWS Cloud                     │
                    │                                            │
Internet ──▶ [ ALB ] ──▶ ┌─────────────────────────────┐       │
                    │     │     ECS Cluster (Fargate)    │       │
                    │     │                               │       │
                    │     │  ┌──────────┐  ┌──────────┐  │       │
                    │     │  │ Frontend │  │ Backend  │  │       │
                    │     │  │  (Nginx) │  │ (Flask)  │  │       │
                    │     │  └──────────┘  └────┬─────┘  │       │
                    │     │                      │        │       │
                    │     └──────────────────────┼────────┘       │
                    │                            │                │
                    │                     [ Amazon RDS ]          │
                    │                      (MySQL 8)              │
                    └──────────────────────────────────────────┘
```

## Prerequisites

- AWS CLI installed and configured
- An AWS account with permissions for ECR, ECS, RDS, VPC, ALB
- Docker running locally

---

## Exercises

### 8.1 — Create an ECR Repository

Amazon ECR (Elastic Container Registry) stores your Docker images.

```bash
# Set your region
export AWS_REGION=us-east-1

# Create repositories for frontend and backend
aws ecr create-repository --repository-name workshop/frontend --region $AWS_REGION
aws ecr create-repository --repository-name workshop/backend --region $AWS_REGION

# Get the registry URI
export ECR_URI=$(aws sts get-caller-identity --query Account --output text).dkr.ecr.$AWS_REGION.amazonaws.com
echo "ECR URI: $ECR_URI"
```

### 8.2 — Build and Push Images

```bash
# Authenticate Docker with ECR
aws ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin $ECR_URI

# Build production images
docker build -t $ECR_URI/workshop/backend:latest -f backend/Dockerfile.prod backend/
docker build -t $ECR_URI/workshop/frontend:latest frontend/

# Push to ECR
docker push $ECR_URI/workshop/backend:latest
docker push $ECR_URI/workshop/frontend:latest
```

### 8.3 — Create the Database (RDS)

```bash
# Create a security group for RDS
aws ec2 create-security-group \
  --group-name workshop-db-sg \
  --description "Security group for workshop database"

# Create the RDS MySQL instance
aws rds create-db-instance \
  --db-instance-identifier workshop-db \
  --db-instance-class db.t3.micro \
  --engine mysql \
  --engine-version 8.0 \
  --master-username ecomuser \
  --master-user-password ecompass123 \
  --allocated-storage 20 \
  --db-name ecommerce_practica \
  --no-publicly-accessible
```

**Note**: In production, use AWS Secrets Manager for credentials.
After RDS is ready, load the schema:
```bash
mysql -h <RDS_ENDPOINT> -u ecomuser -pecompass123 ecommerce_practica < database/ecommerce_practica.sql
```

### 8.4 — Create the ECS Cluster

```bash
# Create an ECS cluster with Fargate
aws ecs create-cluster --cluster-name workshop-cluster

# Verify
aws ecs describe-clusters --clusters workshop-cluster
```

### 8.5 — Create Task Definitions

Create `aws/backend-task-def.json`:

```json
{
  "family": "workshop-backend",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
  "containerDefinitions": [
    {
      "name": "backend",
      "image": "<ECR_URI>/workshop/backend:latest",
      "portMappings": [
        {
          "containerPort": 5000,
          "protocol": "tcp"
        }
      ],
      "environment": [
        {
          "name": "DATABASE_URL",
          "value": "mysql+pymysql://ecomuser:ecompass123@<RDS_ENDPOINT>:3306/ecommerce_practica"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/workshop-backend",
          "awslogs-region": "us-east-1",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
```

```bash
# Register the task definition
aws ecs register-task-definition --cli-input-json file://aws/backend-task-def.json
```

### 8.6 — Create an Application Load Balancer

```bash
# Create ALB
aws elbv2 create-load-balancer \
  --name workshop-alb \
  --subnets <subnet-1> <subnet-2> \
  --security-groups <sg-id>

# Create target groups for frontend and backend
aws elbv2 create-target-group \
  --name workshop-backend-tg \
  --protocol HTTP \
  --port 5000 \
  --vpc-id <vpc-id> \
  --target-type ip \
  --health-check-path /api/health
```

### 8.7 — Create ECS Services

```bash
# Create the backend service
aws ecs create-service \
  --cluster workshop-cluster \
  --service-name backend-service \
  --task-definition workshop-backend \
  --desired-count 2 \
  --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[<subnet-1>,<subnet-2>],securityGroups=[<sg-id>]}" \
  --load-balancers "targetGroupArn=<tg-arn>,containerName=backend,containerPort=5000"
```

### 8.8 — Verify the Deployment

```bash
# Get the ALB DNS name
aws elbv2 describe-load-balancers --names workshop-alb \
  --query 'LoadBalancers[0].DNSName' --output text

# Test the health endpoint
curl http://<ALB_DNS>/api/health

# Check service status
aws ecs describe-services \
  --cluster workshop-cluster \
  --services backend-service \
  --query 'services[0].{status:status,running:runningCount,desired:desiredCount}'
```

### 8.9 — Clean Up AWS Resources

```bash
# Delete ECS services
aws ecs update-service --cluster workshop-cluster --service backend-service --desired-count 0
aws ecs delete-service --cluster workshop-cluster --service backend-service

# Delete cluster
aws ecs delete-cluster --cluster workshop-cluster

# Delete RDS
aws rds delete-db-instance --db-instance-identifier workshop-db --skip-final-snapshot

# Delete ECR repositories
aws ecr delete-repository --repository-name workshop/frontend --force
aws ecr delete-repository --repository-name workshop/backend --force

# Delete ALB and target groups
aws elbv2 delete-load-balancer --load-balancer-arn <alb-arn>
aws elbv2 delete-target-group --target-group-arn <tg-arn>
```

---

## Key AWS Services Used

| Service | Purpose |
|---------|---------|
| ECR | Docker image registry |
| ECS + Fargate | Serverless container orchestration |
| RDS | Managed MySQL database |
| ALB | Load balancing and routing |
| CloudWatch | Logging and monitoring |
| VPC | Network isolation |

---

## Checkpoint
You should be able to:
- [ ] Push Docker images to Amazon ECR
- [ ] Create an ECS cluster with Fargate
- [ ] Deploy containers as ECS services
- [ ] Connect to a managed RDS database
- [ ] Set up an Application Load Balancer
- [ ] Clean up all AWS resources
