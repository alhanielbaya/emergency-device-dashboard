# AWS Deployment Guide

This guide explains how to deploy the Emergency Device Dashboard API to AWS.

## Prerequisites

- AWS CLI installed and configured
- Docker installed locally
- AWS account with appropriate permissions

## Deployment Options

### Option 1: AWS ECS (Elastic Container Service) with Fargate

1. **Create ECR Repository:**
   ```bash
   aws ecr create-repository --repository-name emergency-device-api
   ```

2. **Build and Push Docker Image:**
   ```bash
   # Get login token
   aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com
   
   # Build image
   cd server/Api
   docker build -t emergency-device-api .
   
   # Tag image
   docker tag emergency-device-api:latest <account-id>.dkr.ecr.us-east-1.amazonaws.com/emergency-device-api:latest
   
   # Push to ECR
   docker push <account-id>.dkr.ecr.us-east-1.amazonaws.com/emergency-device-api:latest
   ```

3. **Create ECS Cluster and Service:**
   - Use AWS Console or CLI to create ECS cluster
   - Create task definition with appropriate memory/CPU
   - Configure environment variables (see below)
   - Create service with load balancer

### Option 2: AWS Elastic Beanstalk

1. **Initialize EB Application:**
   ```bash
   cd server
   eb init -p docker emergency-device-api
   ```

2. **Create Environment:**
   ```bash
   eb create production-env
   ```

3. **Deploy:**
   ```bash
   eb deploy
   ```

### Option 3: AWS App Runner

1. **Push code to GitHub**
2. **Connect GitHub repo to App Runner**
3. **Configure build settings:**
   - Build command: `cd server/Api && docker build -t api .`
   - Start command: `docker run -p 8080:8080 api`

## Required Environment Variables

Configure these in your AWS service:

```bash
# Database (use AWS RDS for production)
ConnectionStrings__DefaultConnection=Host=<rds-endpoint>;Port=5432;Database=emergency_dashboard;Username=<username>;Password=<password>

# JWT Configuration
Jwt__Key=<your-super-secret-key-minimum-32-characters>
Jwt__Issuer=EmergencyDeviceDashboard
Jwt__Audience=EmergencyDeviceDashboard

# CORS (your frontend URL)
Cors__AllowedOrigins=https://your-frontend-domain.com

# ASP.NET Core
ASPNETCORE_ENVIRONMENT=Production
ASPNETCORE_URLS=http://+:8080
```

## Security Best Practices

1. **Use AWS Secrets Manager** for sensitive values:
   ```bash
   aws secretsmanager create-secret --name emergency-device-api/jwt-key --secret-string "your-secret-key"
   ```

2. **Use AWS RDS** instead of local PostgreSQL for production

3. **Enable HTTPS** with AWS Certificate Manager

4. **Configure Security Groups** to restrict access

5. **Enable CloudWatch** logging for monitoring

## Health Check Endpoint

The API exposes a health check at `/health` which returns:
```json
{
  "status": "Healthy",
  "checks": []
}
```

Configure your load balancer to use this endpoint for health checks.

## Local Testing with Docker

```bash
cd server
docker-compose up --build
```

This will start both the API and PostgreSQL database locally.

## Troubleshooting

- **Port issues**: Make sure your AWS security group allows inbound traffic on port 8080
- **Database connection**: Verify RDS security group allows connections from ECS/EB instances
- **CORS errors**: Update `Cors__AllowedOrigins` with your actual frontend domain
