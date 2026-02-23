# Frequently Asked Questions (FAQ)

Quick answers to common questions about the CTF Challenge Template.

## General Questions

### What is this template for?

This template helps CTF (Capture-The-Flag) challenge creators quickly build and deploy challenges. It includes:
- Two working sample challenges (CLI and HTTP)
- Complete documentation
- Testing infrastructure
- Docker containerization
- Language-agnostic design

### Do I have to use Python?

No! Python is just used for the examples. You can use any language or framework:
- **HTTP challenges**: Express (Node.js), Django (Python), Go, Rust, etc.
- **CLI challenges**: Node.js, Go, C++, Rust, or any language with socket support

See [LANGUAGE_EXAMPLES.md](LANGUAGE_EXAMPLES.md) for samples in multiple languages.

### Why are flags injected via environment variables?

This approach:
- Keeps flags out of your codebase
- Works with all CTF platforms (CTFd, FBCTF, etc.)
- Supports different flags in different environments (dev, staging, production)
- Integrates seamlessly with Docker and Kubernetes
- Allows flags to be managed securely by the CTF platform

### Do I need Docker?

Docker is highly recommended for:
- Consistent environments across machines
- Easy deployment to CTF platforms
- Simplified testing and validation
- Isolation from host system

However, you can run challenges locally without Docker for development.

## Setup Questions

### How do I get started?

1. Clone the repository
2. Read [SETUP.md](SETUP.md) for prerequisites
3. Run `make build-all` to build sample challenges
4. Run `docker-compose up` to start them
5. Test with the provided examples

See [SETUP.md](SETUP.md) for detailed instructions.

### I get "Docker daemon not running"

**Solution**: Start Docker:
- macOS: Open Docker.app from Applications
- Linux: `sudo systemctl start docker`
- Windows: Start Docker Desktop

Verify: `docker --version`

### "Port already in use" error

**Solution**:
```bash
# Find process on port
lsof -i :1337

# Kill it
kill -9 <PID>

# Or use different port in docker-compose.yml
ports:
  - "2000:1337"  # Use 2000 instead of 1337
```

### Can I change the port?

Yes! Ports are configured externally:

```bash
# Command line
docker run -e FLAG="flag{x}" -p 2000:1337 ctf-cli

# docker-compose.yml
ports:
  - "2000:1337"

# Environment variable in code
PORT = int(os.environ.get('PORT', 1337))
```

## Challenge Creation Questions

### How do I create a new challenge?

1. Create a new directory: `mkdir challenge-my-challenge`
2. Implement your challenge code
3. Create a Dockerfile
4. Add requirements.txt (if needed)
5. Create a README.md
6. Test with Docker

See [DEVELOPMENT.md](DEVELOPMENT.md) for detailed guide.

### Can I use external libraries/packages?

Absolutely! List them in your `requirements.txt` (Python), `package.json` (Node.js), `Cargo.toml` (Rust), etc.

```
# requirements.txt
Flask==2.3.3
requests==2.28.1
pycryptodome==3.15.0
```

### Can I use a database?

Yes! Popular options:
- SQLite (no server needed)
- PostgreSQL
- MongoDB
- MySQL

Just install in your Dockerfile and set connection strings via environment variables.

### Can I use external APIs?

Yes! Your challenge can call external APIs. However:
- Ensure good error handling (API might be down)
- Test that dependencies are available
- Consider timeout and rate limiting

### How do I provide hints?

Add a hint system to your challenge:

```python
# CLI example
if len(submitted) < 5:
    print("Hint: The flag is at least 5 characters long")

# HTTP example
@app.route('/hint')
def get_hint():
    return jsonify({'hint': 'Flags start with "flag{"'})
```

## Testing Questions

### How do I test my challenge?

See [TESTING.md](TESTING.md) for comprehensive testing guide.

Quick test:
```bash
# Test CLI
echo "your_flag" | nc localhost 1337

# Test HTTP
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"your_flag"}'
```

### How do I run automated tests?

```bash
# Using provided test scripts
make test-all

# Or create your own in tests/ directory
bash tests/my_test.sh
```

### How do I test with multiple concurrent connections?

```bash
# CLI stress test
for i in {1..100}; do
    (echo "flag{test}" | nc localhost 1337) &
done
wait

# HTTP load test
ab -n 1000 -c 50 \
  -p test_data.json \
  -T 'application/json' \
  http://localhost:5000/check
```

### Can I test without Docker?

Yes! Run locally:

**Python:**
```bash
FLAG="flag{test}" python3 challenge-cli/server.py
```

**Node.js:**
```bash
FLAG="flag{test}" node challenge-cli/app.js
```

Then test with netcat or curl from another terminal.

## Deployment Questions

### How do I deploy to production?

See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed deployment guide.

Basic steps:
1. Build image: `docker build -t ctf-cli challenge-cli/`
2. Push to registry: `docker push myregistry/ctf-cli`
3. Deploy with flag: `docker run -e FLAG="real{flag}" -p 1337:1337 myregistry/ctf-cli`

### How do I deploy to CTFd?

```bash
# 1. Push image to Docker Hub or ECR
docker build -t yourusername/ctf-cli .
docker push yourusername/ctf-cli:v1.0.0

# 2. In CTFd admin:
# - Create Challenge
# - Type: Docker
# - Image: yourusername/ctf-cli:v1.0.0
# - Port: 1337
# - Flag: CTFd will inject via environment variable
```

### How do I use different flags in different environments?

```bash
# Development
docker run -e FLAG="flag{dev_test}" ctf-cli

# Staging
docker run -e FLAG="flag{staging_test}" ctf-cli

# Production
docker run -e FLAG="ctfd{real_production_flag}" ctf-cli
```

### Can I deploy to Kubernetes?

Yes! See [DEPLOYMENT.md](DEPLOYMENT.md) for Kubernetes examples including:
- Basic Deployment
- Service configuration
- Secret management
- Helm charts

### How do I scale my challenge for many players?

Use container orchestration:

```bash
# Docker Swarm
docker service create \
  -e FLAG="flag{x}" \
  -p 1337:1337 \
  --replicas 5 \
  yourusername/ctf-cli

# Kubernetes
kubectl scale deployment ctf-cli --replicas=5
```

### How do I monitor my challenge?

```bash
# View logs
docker logs -f <container_id>

# Monitor resource usage
docker stats

# Health checks
curl http://localhost:5000/status
```

## Troubleshooting Questions

### My flag isn't being recognized

**Check:**
1. FLAG environment variable is set: `docker inspect <container_id> | grep FLAG`
2. Flag string matches exactly (no extra spaces)
3. Code is correctly reading environment variable
4. Testing with correct flag

```bash
# Debug
docker run -it -e FLAG="test{flag}" ctf-cli bash
# Then inside container: python3 -c "import os; print(os.environ.get('FLAG'))"
```

### Server crashes immediately

Check logs:
```bash
docker run -it -e FLAG="flag{test}" ctf-cli 2>&1 | head -50

# Or check logs after crash
docker logs <container_id>
```

Common issues:
- Missing dependencies (check requirements.txt)
- Port already in use
- Permission denied
- Invalid Python/Node.js code

### Connection timeout

Increase timeout value:
```bash
# netcat
nc -w5 localhost 1337

# curl
curl --connect-timeout 10 http://localhost:5000/check
```

### High memory usage

Optimize your code:
- Close connections properly
- Don't load large files into memory
- Use generators instead of lists
- Monitor with `docker stats`

## Security Questions

### Should I hardcode the flag?

**No!** Always use environment variables:

```python
# ✗ Wrong
FLAG = "flag{actual_flag}"

# ✓ Correct
FLAG = os.environ.get('FLAG')
```

### How do I prevent flag leakage?

- Don't log the flag
- Don't include it in error messages
- Don't send it in responses (only success/failure)
- Don't commit it to git

```python
# ✗ Wrong - logs the flag
logger.info(f"Flag: {FLAG}")

# ✓ Correct - logs only result
logger.info(f"Flag check result: {'correct' if submitted == FLAG else 'incorrect'}")
```

### Should I implement rate limiting?

Recommended for:
- HTTP challenges (prevent brute forcing)
- Publicly available challenges (prevent DoS)
- High-value flags (prevent automated solving)

```python
# Simple rate limiting
from collections import defaultdict
from time import time

attempts = defaultdict(list)

def check_rate_limit(client_ip, max_per_minute=5):
    now = time()
    attempts[client_ip] = [t for t in attempts[client_ip] if now - t < 60]
    if len(attempts[client_ip]) >= max_per_minute:
        return False
    attempts[client_ip].append(now)
    return True
```

### How do I secure my Docker image?

- Use specific base image versions (not `latest`)
- Scan dependencies for vulnerabilities: `trivy image myimage`
- Use minimal base images (alpine, slim variants)
- Run as non-root user
- Don't include secrets in the image

```dockerfile
# Good practice
FROM python:3.9-slim
RUN useradd -m ctfuser
USER ctfuser
```

## Advanced Questions

### Can I make multi-part challenges?

Yes! Design it as sequential steps:

```python
# Part 1
part1_answer = input("Part 1: ")
if part1_answer == ANSWER1:
    print("Part 1 correct!")
    # Part 2
    part2_answer = input("Part 2: ")
    if part2_answer == ANSWER2:
        print("Part 2 correct!")
        # Final flag
        final_flag = input("Final flag: ")
        if final_flag == FLAG:
            print("All correct!")
```

### Can I make challenges with files/data?

Yes! Include in Docker:

```dockerfile
FROM python:3.9-slim
WORKDIR /app
COPY data/ /app/data/  # Copy data directory
COPY app.py .
ENV FLAG=flag{default}
CMD ["python3", "app.py"]
```

Then access in code:
```python
with open('/app/data/secret.txt') as f:
    data = f.read()
```

### Can I integrate with external services?

Yes! Make API calls from your challenge:

```python
import requests

try:
    response = requests.get('https://api.example.com/data', timeout=5)
    data = response.json()
except Exception as e:
    print(f"API error: {e}")
    # Gracefully handle failure
```

### How do I version my challenges?

Use Docker image tags:

```bash
# Development
docker tag ctf-cli:latest ctf-cli:dev

# Release versions
docker tag ctf-cli:latest myregistry/ctf-cli:v1.0.0
docker tag ctf-cli:latest myregistry/ctf-cli:v1.0.1

# Push all
docker push myregistry/ctf-cli:v1.0.0
```

## Where do I go for more help?

- **[SETUP.md](SETUP.md)** - Environment setup
- **[DEVELOPMENT.md](DEVELOPMENT.md)** - Creating challenges
- **[TESTING.md](TESTING.md)** - Testing strategies
- **[DEPLOYMENT.md](DEPLOYMENT.md)** - Production deployment
- **[LANGUAGE_EXAMPLES.md](LANGUAGE_EXAMPLES.md)** - Code samples
- **Challenge README files** - Challenge-specific documentation
- **GitHub Issues** - Report bugs or ask questions

## Still have questions?

Check the relevant documentation file or open an issue on GitHub!
