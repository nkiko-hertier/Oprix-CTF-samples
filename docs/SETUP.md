# Setup Guide

Complete setup instructions for using the CTF Challenge Template repository.

## Prerequisites

Before you begin, ensure you have the following installed on your system:

### Required

- **Docker** (version 20.10 or later)
  - [Install Docker](https://docs.docker.com/get-docker/)
  - Verify: `docker --version`
- **Docker Compose** (version 1.29 or later)
  - Usually included with Docker Desktop
  - Verify: `docker-compose --version`

### Optional but Recommended

- **netcat (nc)** - for testing CLI challenges
  - Ubuntu/Debian: `sudo apt-get install netcat-openbsd`
  - macOS: `brew install netcat-openbsd`
  - Verify: `nc -h`
- **curl** - for testing HTTP challenges
  - Ubuntu/Debian: `sudo apt-get install curl`
  - macOS: `brew install curl`
  - Verify: `curl --version`
- **jq** - for parsing JSON responses
  - Ubuntu/Debian: `sudo apt-get install jq`
  - macOS: `brew install jq`
  - Verify: `jq --version`
- **make** - for using Makefile shortcuts
  - Ubuntu/Debian: `sudo apt-get install make`
  - macOS: Usually pre-installed, or `brew install make`
  - Verify: `make --version`

## Installation

### 1. Clone the Repository

```bash
# Using HTTPS
git clone https://github.com/yourusername/ctf-challenge-template.git
cd ctf-challenge-template

# Or using SSH
git clone git@github.com:yourusername/ctf-challenge-template.git
cd ctf-challenge-template
```

### 2. Verify Directory Structure

```bash
# List the directory structure
tree -L 2

# Or if tree is not installed
find . -maxdepth 2 -type d | sort
```

Expected output:
```
.
├── challenge-cli/
│   ├── server.py
│   ├── Dockerfile
│   ├── requirements.txt
│   └── README.md
├── challenge-http/
│   ├── app.py
│   ├── Dockerfile
│   ├── requirements.txt
│   └── README.md
├── docs/
│   ├── SETUP.md
│   ├── DEVELOPMENT.md
│   ├── TESTING.md
│   ├── DEPLOYMENT.md
│   ├── LANGUAGE_EXAMPLES.md
│   └── FAQ.md
├── tests/
│   ├── test_cli.sh
│   ├── test_http.sh
│   └── validate.sh
├── docker-compose.yml
├── Makefile
├── README.md
├── .gitignore
└── LICENSE
```

### 3. Build Docker Images

```bash
# Build both sample challenges
make build-all

# Or build individually
make build-cli    # Build CLI challenge image
make build-http   # Build HTTP challenge image
```

Verify the images were created:
```bash
docker images | grep ctf
```

Expected output:
```
ctf-http    latest    abc123def    2 minutes ago    456MB
ctf-cli     latest    def456abc    2 minutes ago    123MB
```

## Quick Start

### Option 1: Using docker-compose (Recommended)

This is the easiest way to get both challenges running:

```bash
# Start all services
docker-compose up

# Output should show:
# cli-challenge  | [*] CTF Challenge Server started on 0.0.0.0:1337
# http-challenge | [*] CTF Challenge Server starting on 0.0.0.0:5000
```

In another terminal, test the challenges:

```bash
# Test CLI challenge
echo "flag{demo}" | nc localhost 1337

# Test HTTP challenge (in development, use default flag)
curl http://localhost:5000/
```

Stop the services:
```bash
docker-compose down
```

### Option 2: Using Makefile

```bash
# Build and run all tests
make test-all

# Or run individual tests
make test-cli   # Run CLI challenge test
make test-http  # Run HTTP challenge test
```

### Option 3: Manual Docker Commands

```bash
# Run CLI challenge
docker run -it -e FLAG="flag{my_flag}" -p 1337:1337 ctf-cli

# In another terminal:
echo "flag{my_flag}" | nc localhost 1337
```

```bash
# Run HTTP challenge
docker run -it -e FLAG="flag{my_flag}" -p 5000:5000 ctf-http

# In another terminal:
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"flag{my_flag}"}'
```

## Configuration

### Environment Variables

Both challenges support environment variables for customization:

```bash
# FLAG - The flag that will be validated
docker run -e FLAG="real{flag_value}" -p 1337:1337 ctf-cli

# PORT - Custom port (override default)
docker run -e FLAG="test" -e PORT=2000 -p 2000:2000 ctf-cli
```

### Docker Compose Configuration

Edit `docker-compose.yml` to customize:

```yaml
services:
  cli-challenge:
    environment:
      - FLAG=flag{your_custom_cli_flag}
      - PORT=1337

  http-challenge:
    environment:
      - FLAG=flag{your_custom_http_flag}
      - PORT=5000
```

### Makefile Configuration

The Makefile has convenient shortcuts. You can customize default flags:

```makefile
# In Makefile, modify these lines:
run-cli:
	docker run -it -e FLAG="flag{example_cli}" -p 1337:1337 --rm ctf-cli

run-http:
	docker run -it -e FLAG="flag{example_http}" -p 5000:5000 --rm ctf-http
```

## Verifying Installation

### Check Docker Setup

```bash
# Test Docker installation
docker run hello-world

# Test Docker Compose
docker-compose --version

# Test Docker daemon is running
docker ps
```

### Check Sample Challenges

```bash
# Build and test CLI challenge
docker build -t ctf-cli challenge-cli/
docker run -it -e FLAG="test" -p 1337:1337 --rm ctf-cli &
sleep 1
echo "test" | nc localhost 1337
# Expected: "Correct! You've captured the flag."

# Build and test HTTP challenge
docker build -t ctf-http challenge-http/
docker run -it -e FLAG="test" -p 5000:5000 --rm ctf-http &
sleep 2
curl http://localhost:5000/status
# Expected: JSON response with status: "running"
```

## Troubleshooting

### Docker daemon not running

**Error**: `Cannot connect to Docker daemon`

**Solution**:
```bash
# On macOS with Docker Desktop
open /Applications/Docker.app

# On Linux
sudo systemctl start docker

# Verify
docker ps
```

### Port already in use

**Error**: `Bind for 0.0.0.0:1337 failed: port is already allocated`

**Solution**:
```bash
# Find process using the port
lsof -i :1337

# Kill the process (replace PID with actual process ID)
kill -9 <PID>

# Or use a different port
docker run -e FLAG="test" -p 2000:1337 ctf-cli
```

### Permission denied errors

**Error**: `Permission denied while trying to connect to Docker daemon`

**Solution**:
```bash
# Add your user to docker group
sudo usermod -aG docker $USER

# Apply group changes (log out and back in, or:)
newgrp docker

# Verify
docker ps
```

### Out of disk space

**Error**: `No space left on device`

**Solution**:
```bash
# Clean up Docker images and containers
docker system prune -a

# Remove unused images
docker image prune -a

# Check disk space
df -h
```

### Build failures

**Error**: Docker build fails with network errors

**Solution**:
```bash
# Rebuild without cache
docker build --no-cache -t ctf-cli challenge-cli/

# Check network connectivity
docker run --rm python:3.9-slim ping -c 1 google.com
```

## Next Steps

1. **Understand the samples**: Read [challenge-cli/README.md](../challenge-cli/README.md) and [challenge-http/README.md](../challenge-http/README.md)
2. **Learn to create challenges**: See [DEVELOPMENT.md](DEVELOPMENT.md)
3. **Test thoroughly**: Review [TESTING.md](TESTING.md)
4. **Deploy to production**: Follow [DEPLOYMENT.md](DEPLOYMENT.md)

## Additional Resources

- [Docker Official Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [netcat Tutorial](https://linux.die.net/man/1/nc)

## Getting Help

If you encounter issues:

1. Check [FAQ.md](FAQ.md) for common questions
2. Review the challenge-specific README files
3. Check Docker logs: `docker logs <container_id>`
4. Verify environment variables: `docker inspect <container_id>`
5. Open an issue on the repository with error details
