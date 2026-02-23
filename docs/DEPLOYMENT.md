# Deployment Guide

Production deployment strategies for CTF challenges.

## Table of Contents

1. [Pre-Deployment Checklist](#pre-deployment-checklist)
2. [Docker Registry Deployment](#docker-registry-deployment)
3. [CTF Platform Integration](#ctf-platform-integration)
4. [Cloud Deployment](#cloud-deployment)
5. [Kubernetes Deployment](#kubernetes-deployment)
6. [Security Considerations](#security-considerations)
7. [Monitoring and Logging](#monitoring-and-logging)
8. [Troubleshooting](#troubleshooting)

## Pre-Deployment Checklist

Before deploying to production, ensure:

### Code Quality
- [ ] Code is reviewed and tested
- [ ] No hardcoded flags, credentials, or secrets
- [ ] Environment variables are properly used
- [ ] Error handling is comprehensive
- [ ] Logging is implemented

### Testing
- [ ] Unit tests pass locally
- [ ] Integration tests pass
- [ ] Load testing completed
- [ ] Security testing performed
- [ ] All edge cases handled

### Documentation
- [ ] README.md is complete
- [ ] Inline code comments are clear
- [ ] Environment variables documented
- [ ] Deployment instructions written
- [ ] Troubleshooting guide provided

### Docker Image
- [ ] Dockerfile is optimized (minimal size)
- [ ] Base image is trusted and updated
- [ ] All dependencies are pinned to specific versions
- [ ] Health checks are configured
- [ ] Non-root user is used (recommended)

### Security
- [ ] No sensitive data in images
- [ ] Dependencies are scanned for vulnerabilities
- [ ] Image is signed (optional)
- [ ] Rate limiting is implemented (if needed)
- [ ] Input validation is strict

## Docker Registry Deployment

### Push to Docker Hub

```bash
# 1. Build the image
docker build -t ctf-cli challenge-cli/

# 2. Tag for Docker Hub
docker tag ctf-cli yourusername/ctf-cli:v1.0.0
docker tag ctf-cli yourusername/ctf-cli:latest

# 3. Push to registry
docker push yourusername/ctf-cli:v1.0.0
docker push yourusername/ctf-cli:latest

# 4. Deploy
docker run -e FLAG="real{flag}" -p 1337:1337 yourusername/ctf-cli:v1.0.0
```

### Push to Amazon ECR

```bash
# 1. Get AWS credentials
aws ecr get-login-password --region us-east-1 | \
  docker login --username AWS --password-stdin 123456789.dkr.ecr.us-east-1.amazonaws.com

# 2. Create ECR repository
aws ecr create-repository --repository-name ctf-cli --region us-east-1

# 3. Tag image
docker tag ctf-cli:latest 123456789.dkr.ecr.us-east-1.amazonaws.com/ctf-cli:v1.0.0

# 4. Push
docker push 123456789.dkr.ecr.us-east-1.amazonaws.com/ctf-cli:v1.0.0

# 5. Run from ECR
docker run -e FLAG="real{flag}" \
  123456789.dkr.ecr.us-east-1.amazonaws.com/ctf-cli:v1.0.0
```

### Push to GitHub Container Registry

```bash
# 1. Authenticate
echo $CR_PAT | docker login ghcr.io -u USERNAME --password-stdin

# 2. Tag image
docker tag ctf-cli ghcr.io/username/ctf-cli:v1.0.0

# 3. Push
docker push ghcr.io/username/ctf-cli:v1.0.0

# 4. Run from GHCR
docker run -e FLAG="real{flag}" ghcr.io/username/ctf-cli:v1.0.0
```

## CTF Platform Integration

### CTFd Integration

CTFd is a popular open-source CTF platform.

#### Docker-based Challenge

```bash
# 1. Create challenge container
docker run -d \
  --name ctf-cli-challenge \
  -e FLAG="ctfd{real_flag_123}" \
  -p 1337:1337 \
  yourusername/ctf-cli:v1.0.0

# 2. In CTFd admin panel:
# - Create Challenge
# - Type: "Dynamic Docker"
# - Image: yourusername/ctf-cli:v1.0.0
# - Port: 1337
# - Environment Variables: FLAG=ctfd{real_flag}
```

#### Flag Format

CTFd typically expects flags in format: `ctfd{flag_content}`

Update your validation to accept this:

```python
# In app.py or server.py
import os

FLAG = os.environ.get('FLAG', 'ctfd{default_flag}')
# This allows CTFd to inject flags like: ctfd{real_flag_123}
```

### FBCTF Integration

FBCTF is Facebook's CTF platform.

```bash
# Check FBCTF documentation for flag injection
# Usually similar to CTFd with environment variables

docker run -d \
  --name fbctf-challenge \
  -e FLAG="fbctf{real_flag_123}" \
  -p 1337:1337 \
  yourusername/ctf-cli:v1.0.0
```

## Cloud Deployment

### AWS ECS Deployment

```bash
# 1. Create ECR repository (see Docker Registry section)

# 2. Create ECS task definition
cat > task-definition.json << 'EOF'
{
  "family": "ctf-cli-challenge",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
  "networkMode": "awsvpc",
  "containerDefinitions": [
    {
      "name": "ctf-cli",
      "image": "123456789.dkr.ecr.us-east-1.amazonaws.com/ctf-cli:v1.0.0",
      "portMappings": [
        {
          "containerPort": 1337,
          "hostPort": 1337,
          "protocol": "tcp"
        }
      ],
      "environment": [
        {
          "name": "FLAG",
          "value": "aws{real_flag_123}"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/ctf-cli",
          "awslogs-region": "us-east-1",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
EOF

# 3. Register task definition
aws ecs register-task-definition --cli-input-json file://task-definition.json

# 4. Create ECS service
aws ecs create-service \
  --cluster ctf-cluster \
  --service-name ctf-cli-service \
  --task-definition ctf-cli-challenge \
  --desired-count 1 \
  --launch-type FARGATE
```

### Google Cloud Run

Google Cloud Run is great for HTTP-based challenges:

```bash
# 1. Build and push to Google Container Registry
gcloud builds submit --tag gcr.io/PROJECT_ID/ctf-http

# 2. Deploy to Cloud Run
gcloud run deploy ctf-http-challenge \
  --image gcr.io/PROJECT_ID/ctf-http \
  --platform managed \
  --region us-central1 \
  --set-env-vars FLAG=gcp{real_flag_123} \
  --allow-unauthenticated \
  --port 5000

# 3. Get service URL
gcloud run services list
```

### Azure Container Instances

```bash
# 1. Push to Azure Container Registry
az acr build --registry myregistry --image ctf-http:v1.0.0 challenge-http/

# 2. Create container instance
az container create \
  --resource-group myresourcegroup \
  --name ctf-http-challenge \
  --image myregistry.azurecr.io/ctf-http:v1.0.0 \
  --ports 5000 \
  --environment-variables FLAG=azure{real_flag_123} \
  --registry-login-server myregistry.azurecr.io \
  --registry-username <username> \
  --registry-password <password>
```

## Kubernetes Deployment

### Basic Kubernetes Deployment

```yaml
# deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ctf-cli-challenge
spec:
  replicas: 3
  selector:
    matchLabels:
      app: ctf-cli
  template:
    metadata:
      labels:
        app: ctf-cli
    spec:
      containers:
      - name: ctf-cli
        image: yourusername/ctf-cli:v1.0.0
        imagePullPolicy: Always
        ports:
        - containerPort: 1337
        env:
        - name: FLAG
          valueFrom:
            secretKeyRef:
              name: ctf-secrets
              key: cli-flag
        resources:
          requests:
            cpu: 100m
            memory: 128Mi
          limits:
            cpu: 500m
            memory: 512Mi
        livenessProbe:
          tcpSocket:
            port: 1337
          initialDelaySeconds: 10
          periodSeconds: 30

---
apiVersion: v1
kind: Service
metadata:
  name: ctf-cli-service
spec:
  type: LoadBalancer
  selector:
    app: ctf-cli
  ports:
  - protocol: TCP
    port: 1337
    targetPort: 1337
```

Create secret:
```bash
kubectl create secret generic ctf-secrets \
  --from-literal=cli-flag="kubernetes{real_flag_123}"

kubectl apply -f deployment.yaml
```

### Helm Chart (Recommended)

Create a Helm chart for easier management:

```yaml
# values.yaml
replicaCount: 3

image:
  repository: yourusername/ctf-cli
  tag: v1.0.0
  pullPolicy: Always

service:
  type: LoadBalancer
  port: 1337

env:
  FLAG: kubernetes{real_flag_123}

resources:
  limits:
    cpu: 500m
    memory: 512Mi
  requests:
    cpu: 100m
    memory: 128Mi
```

Install:
```bash
helm create ctf-challenges
helm install ctf-challenge ./ctf-challenges -f values.yaml
```

## Security Considerations

### 1. Never Log Flags

```python
# ✗ Wrong - logs the actual flag
logger.info(f"Flag comparison: {submitted} == {FLAG}")

# ✓ Correct - logs only the result
logger.info(f"Flag submission result: {'correct' if submitted == FLAG else 'incorrect'}")
```

### 2. Sanitize Inputs

```python
# Limit input size
submitted = input()[:1024]  # Max 1KB

# Remove null bytes
submitted = submitted.replace('\x00', '')

# Validate format
if len(submitted) > 0 and len(submitted) < 1024:
    # Process
```

### 3. Use Secrets Management

**Kubernetes Secrets:**
```bash
kubectl create secret generic ctf-flags \
  --from-literal=cli-flag="kubernetes{secret_flag}" \
  --from-literal=http-flag="kubernetes{secret_flag}"
```

**AWS Secrets Manager:**
```bash
aws secretsmanager create-secret \
  --name ctf/cli-flag \
  --secret-string "aws{secret_flag}"

# Retrieve in container
aws secretsmanager get-secret-value \
  --secret-id ctf/cli-flag \
  --query SecretString \
  --output text
```

### 4. Rate Limiting

```python
# Simple rate limiting
from collections import defaultdict
from time import time

client_attempts = defaultdict(list)

def check_rate_limit(client_ip, max_attempts=5, window=60):
    now = time()
    client_attempts[client_ip] = [t for t in client_attempts[client_ip] if now - t < window]
    
    if len(client_attempts[client_ip]) >= max_attempts:
        return False
    
    client_attempts[client_ip].append(now)
    return True
```

### 5. Run as Non-root User

```dockerfile
# In Dockerfile
RUN useradd -m -u 1000 ctfuser
USER ctfuser

CMD ["python3", "app.py"]
```

## Monitoring and Logging

### Container Logging

```bash
# View logs
docker logs <container_id>

# Follow logs
docker logs -f <container_id>

# Tail last 50 lines
docker logs --tail 50 <container_id>
```

### Kubernetes Logging

```bash
# View logs
kubectl logs deployment/ctf-cli-challenge

# Follow logs
kubectl logs -f deployment/ctf-cli-challenge

# View logs from specific pod
kubectl logs <pod_name>
```

### Application Metrics

Track in your challenge code:

```python
import json
from datetime import datetime

# Log attempts
with open('attempts.log', 'a') as f:
    log_entry = {
        'timestamp': datetime.now().isoformat(),
        'client': client_address,
        'correct': submitted == FLAG,
        'flag_length': len(submitted)
    }
    f.write(json.dumps(log_entry) + '\n')
```

### Health Checks

**CLI Challenge:**
```bash
# Add health check port
PORT_HEALTH=9000

# Check in separate thread/process
# Respond to health check on port 9000
```

**HTTP Challenge:**
```bash
# Already has /status endpoint
curl http://localhost:5000/status
```

Docker health check:
```dockerfile
HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
    CMD curl -f http://localhost:5000/status || exit 1
```

## Troubleshooting

### Challenge Won't Start

```bash
# Check logs
docker logs <container_id>

# Rebuild without cache
docker build --no-cache -t ctf-cli challenge-cli/

# Run with debug output
docker run -it -e FLAG="test" ctf-cli bash
# Then manually run: python3 server.py
```

### Port Conflicts

```bash
# Find process on port
lsof -i :1337

# Kill it
kill -9 <PID>

# Or use different port
docker run -e FLAG="test" -p 2000:1337 ctf-cli
```

### Flag Not Being Validated

```bash
# Verify flag is set
docker inspect <container_id> | grep -A5 "Env"

# Test flag comparison manually
docker exec <container_id> python3 -c "
import os
FLAG = os.environ.get('FLAG', 'default')
print(f'FLAG={FLAG}')
print(f'len={len(FLAG)}')
"

# Check for encoding issues
echo -n "flag_value" | od -c
```

### Performance Issues

```bash
# Monitor resource usage
docker stats

# Check for bottlenecks
docker run --cpus="1" --memory="512m" -e FLAG="test" ctf-cli

# Scale horizontally (Kubernetes)
kubectl scale deployment ctf-cli-challenge --replicas=5
```

## Deployment Checklist

Before going live:

- [ ] Image builds successfully
- [ ] Image size is reasonable (< 500MB)
- [ ] No vulnerabilities in dependencies (scan with Trivy)
- [ ] FLAG environment variable is properly injected
- [ ] Health checks pass
- [ ] Logging is working
- [ ] Monitoring is set up
- [ ] Rate limiting is working
- [ ] Error handling is comprehensive
- [ ] Documentation is complete
- [ ] Team has access to logs and metrics
- [ ] Incident response plan is in place
- [ ] Rollback procedure is documented

## Example Production Deployment

```bash
# 1. Build and scan image
docker build -t ctf-cli:v1.0.0 challenge-cli/
trivy image ctf-cli:v1.0.0

# 2. Push to registry
docker tag ctf-cli:v1.0.0 myregistry.azurecr.io/ctf-cli:v1.0.0
docker push myregistry.azurecr.io/ctf-cli:v1.0.0

# 3. Deploy with secret
kubectl create secret generic ctf-cli-flag --from-literal=flag="real{production_flag}"
kubectl apply -f deployment.yaml

# 4. Verify deployment
kubectl get pods
kubectl logs -f deployment/ctf-cli-challenge

# 5. Monitor
kubectl describe deployment ctf-cli-challenge
docker stats
```

## Next Steps

- [TESTING.md](TESTING.md) - Testing strategies
- [LANGUAGE_EXAMPLES.md](LANGUAGE_EXAMPLES.md) - Code samples
- [FAQ.md](FAQ.md) - Common questions
