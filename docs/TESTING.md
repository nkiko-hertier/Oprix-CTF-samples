# Testing Guide

Comprehensive testing strategies for CTF challenges.

## Table of Contents

1. [Quick Testing](#quick-testing)
2. [Manual Testing](#manual-testing)
3. [Automated Testing](#automated-testing)
4. [Test Scripts](#test-scripts)
5. [Testing with docker-compose](#testing-with-docker-compose)
6. [Common Test Scenarios](#common-test-scenarios)
7. [Debugging Failed Tests](#debugging-failed-tests)
8. [Load Testing](#load-testing)

## Quick Testing

### Test CLI Challenge (Fastest)

```bash
# Terminal 1: Start server
docker run -it -e FLAG="test{flag}" -p 1337:1337 ctf-cli

# Terminal 2: Test with correct flag
echo "test{flag}" | nc localhost 1337
# Expected: "Correct! You've captured the flag."

# Test with wrong flag
echo "wrong" | nc localhost 1337
# Expected: "Incorrect. Try again."
```

### Test HTTP Challenge (Fastest)

```bash
# Terminal 1: Start server
docker run -it -e FLAG="test{flag}" -p 5000:5000 ctf-http

# Terminal 2: Test correct flag
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"test{flag}"}'
# Expected: {"correct": true, "message": "Congratulations! You captured the flag!"}

# Test wrong flag
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"wrong"}'
# Expected: {"correct": false, "message": "Flag is incorrect. Try again."}
```

## Manual Testing

### CLI Challenge Manual Tests

**Test 1: Correct Flag Submission**
```bash
# Start server
docker run -it -e FLAG="flag{correct}" -p 1337:1337 ctf-cli

# Connect and submit flag
echo "flag{correct}" | nc -w2 localhost 1337

# Expected output: "Correct! You've captured the flag."
```

**Test 2: Incorrect Flag Submission**
```bash
echo "flag{wrong}" | nc -w2 localhost 1337

# Expected output: "Incorrect. Try again."
```

**Test 3: Empty Submission**
```bash
echo "" | nc -w2 localhost 1337

# Expected output: "Incorrect. Try again."
```

**Test 4: Whitespace Handling**
```bash
# Test with leading/trailing whitespace
echo "  flag{correct}  " | nc -w2 localhost 1337

# Expected output: "Correct! You've captured the flag."
# (Indicates server properly strips whitespace)
```

**Test 5: Multiple Connections**
```bash
# Start server
docker run -it -e FLAG="flag{test}" -p 1337:1337 ctf-cli

# Open multiple connections simultaneously
(echo "flag{test}" | nc -w2 localhost 1337) &
(echo "wrong" | nc -w2 localhost 1337) &
(echo "flag{test}" | nc -w2 localhost 1337) &
wait

# All should complete without errors
```

**Test 6: Connection Timeout**
```bash
# Connect without sending data
timeout 5 nc -w5 localhost 1337

# Server should handle gracefully (timeout closes connection)
```

### HTTP Challenge Manual Tests

**Test 1: Correct Flag via JSON**
```bash
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"flag{correct}"}'

# Expected: 200 OK, {"correct": true, "message": "..."}
```

**Test 2: Incorrect Flag via JSON**
```bash
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"flag{wrong}"}'

# Expected: 200 OK, {"correct": false, "message": "..."}
```

**Test 3: Missing Flag Field**
```bash
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"no_flag_here":"value"}'

# Expected: 400 Bad Request, error about missing field
```

**Test 4: Malformed JSON**
```bash
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{invalid json}'

# Expected: 400 Bad Request, error about JSON format
```

**Test 5: GET Request (Wrong Method)**
```bash
curl -X GET http://localhost:5000/check

# Expected: 405 Method Not Allowed
```

**Test 6: Instructions Page**
```bash
curl http://localhost:5000/

# Expected: 200 OK, JSON with instructions
```

**Test 7: Status Endpoint**
```bash
curl http://localhost:5000/status

# Expected: 200 OK, {"status": "running", ...}
```

**Test 8: Whitespace in Flag**
```bash
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"  flag{correct}  "}'

# Expected: {"correct": true} if server properly strips whitespace
```

## Automated Testing

### Using Provided Test Scripts

```bash
# From repository root
make test-all          # Test both challenges
make test-cli          # Test only CLI
make test-http         # Test only HTTP

# Or run scripts directly
bash tests/test_cli.sh
bash tests/test_http.sh
bash tests/validate.sh
```

### Understanding Test Output

**Successful Test Output:**
```
✓ CLI challenge built successfully
✓ Container started
✓ Correct flag test passed
✓ Incorrect flag test passed
✓ Container cleanup successful
Overall: PASS
```

**Failed Test Output:**
```
✓ CLI challenge built successfully
✓ Container started
✗ Correct flag test failed
Expected: "Correct!"
Got: <empty>
Overall: FAIL
```

## Test Scripts

### CLI Test Script (`tests/test_cli.sh`)

```bash
#!/bin/bash
set -e

echo "[*] Building CLI challenge..."
docker build -t ctf-cli-test challenge-cli/

echo "[*] Starting CLI container..."
docker run -d \
  --name ctf-cli-test-container \
  -e FLAG="testflag{cli_challenge_v1}" \
  -p 1337:1337 \
  ctf-cli-test

sleep 1

echo "[*] Testing correct flag..."
RESULT=$(echo "testflag{cli_challenge_v1}" | nc -w2 localhost 1337)
if echo "$RESULT" | grep -q "Correct"; then
    echo "✓ Correct flag test PASSED"
else
    echo "✗ Correct flag test FAILED"
    echo "Response: $RESULT"
fi

echo "[*] Testing incorrect flag..."
RESULT=$(echo "wrongflag" | nc -w2 localhost 1337)
if echo "$RESULT" | grep -q "Incorrect"; then
    echo "✓ Incorrect flag test PASSED"
else
    echo "✗ Incorrect flag test FAILED"
    echo "Response: $RESULT"
fi

echo "[*] Cleaning up..."
docker stop ctf-cli-test-container
docker rm ctf-cli-test-container

echo "[*] All CLI tests completed!"
```

### HTTP Test Script (`tests/test_http.sh`)

```bash
#!/bin/bash
set -e

echo "[*] Building HTTP challenge..."
docker build -t ctf-http-test challenge-http/

echo "[*] Starting HTTP container..."
docker run -d \
  --name ctf-http-test-container \
  -e FLAG="testflag{http_challenge_v1}" \
  -p 5000:5000 \
  ctf-http-test

sleep 2

echo "[*] Testing correct flag..."
RESULT=$(curl -s -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"testflag{http_challenge_v1}"}')
if echo "$RESULT" | grep -q '"correct": true'; then
    echo "✓ Correct flag test PASSED"
else
    echo "✗ Correct flag test FAILED"
    echo "Response: $RESULT"
fi

echo "[*] Testing incorrect flag..."
RESULT=$(curl -s -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"wrongflag"}')
if echo "$RESULT" | grep -q '"correct": false'; then
    echo "✓ Incorrect flag test PASSED"
else
    echo "✗ Incorrect flag test FAILED"
    echo "Response: $RESULT"
fi

echo "[*] Cleaning up..."
docker stop ctf-http-test-container
docker rm ctf-http-test-container

echo "[*] All HTTP tests completed!"
```

## Testing with docker-compose

### Simple docker-compose Test

```bash
# Start all services
docker-compose up -d

# Wait for services to be ready
sleep 3

# Test CLI
echo "flag{dev_cli_test_flag}" | nc localhost 1337

# Test HTTP
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"flag{dev_http_test_flag}"}'

# Check logs
docker-compose logs

# Stop services
docker-compose down
```

### Advanced docker-compose Testing

Create `docker-compose.test.yml`:

```yaml
version: '3.8'

services:
  cli-challenge:
    build: ./challenge-cli
    environment:
      - FLAG=flag{test_cli_automated}
    ports:
      - "1337:1337"

  http-challenge:
    build: ./challenge-http
    environment:
      - FLAG=flag{test_http_automated}
    ports:
      - "5000:5000"

  test-runner:
    image: alpine:latest
    depends_on:
      - cli-challenge
      - http-challenge
    entrypoint: |
      sh -c 'apk add curl netcat-openbsd &&
      sleep 3 &&
      echo "flag{test_cli_automated}" | nc cli-challenge 1337 &&
      curl -X POST http://http-challenge:5000/check \
        -H "Content-Type: application/json" \
        -d "{\"flag\":\"flag{test_http_automated}\"}"'
```

Run:
```bash
docker-compose -f docker-compose.test.yml up --abort-on-container-exit
```

## Common Test Scenarios

### Scenario 1: Fresh Build and Test

```bash
#!/bin/bash

# Build from scratch (no cache)
docker build --no-cache -t ctf-cli challenge-cli/

# Run with test flag
docker run -it -e FLAG="test{new}" -p 1337:1337 ctf-cli

# In another terminal
echo "test{new}" | nc localhost 1337
```

### Scenario 2: Test with Multiple Flags

```bash
#!/bin/bash

FLAGS=("flag{test1}" "flag{test2}" "flag{dev}")

for flag in "${FLAGS[@]}"; do
    echo "[*] Testing with flag: $flag"
    
    docker run -d --name test-$RANDOM \
      -e FLAG="$flag" \
      -p 1337:1337 \
      ctf-cli
    
    sleep 1
    
    if echo "$flag" | nc -w2 localhost 1337 | grep -q "Correct"; then
        echo "✓ Flag validation works"
    fi
    
    docker stop test-$RANDOM && docker rm test-$RANDOM
done
```

### Scenario 3: Test with Different Ports

```bash
#!/bin/bash

PORT=2000

docker run -d --name test-custom-port \
  -e FLAG="test{flag}" \
  -e PORT=$PORT \
  -p $PORT:$PORT \
  ctf-cli

sleep 1

echo "test{flag}" | nc -w2 localhost $PORT

docker stop test-custom-port && docker rm test-custom-port
```

### Scenario 4: Health Check Verification

```bash
#!/bin/bash

# Start container and get ID
CONTAINER_ID=$(docker run -d \
  -e FLAG="test{flag}" \
  -p 5000:5000 \
  ctf-http)

sleep 2

# Check health
docker inspect --format='{{.State.Health.Status}}' $CONTAINER_ID

# Or check manually
curl http://localhost:5000/status || echo "Unhealthy"

docker stop $CONTAINER_ID
docker rm $CONTAINER_ID
```

## Debugging Failed Tests

### Common Issues and Solutions

**Issue: "Port already in use"**
```bash
# Find process on port
lsof -i :1337

# Kill it
kill -9 <PID>

# Or use different port
docker run -e FLAG="test" -p 2000:1337 ctf-cli
```

**Issue: "Connection refused"**
```bash
# Container might not have started
docker ps

# Check logs
docker logs <container_id>

# Increase wait time in test
sleep 2  # instead of sleep 1
```

**Issue: "Timeout waiting for response"**
```bash
# Container might be hung
docker stats  # Check CPU/memory

# Increase socket timeout
nc -w5 localhost 1337

# Check for infinite loops in code
```

**Issue: "Wrong output from server"**
```bash
# Run server locally to debug
FLAG="test" python3 challenge-cli/server.py

# Check exact output (show special characters)
echo "test" | nc localhost 1337 | od -c

# Compare expected vs actual
EXPECTED="Correct! You've captured the flag."
ACTUAL=$(echo "test" | nc -w2 localhost 1337)
echo "Expected: $EXPECTED"
echo "Actual:   $ACTUAL"
```

### Enable Verbose Logging

**Python:**
```python
import logging
logging.basicConfig(level=logging.DEBUG)
logger = logging.getLogger(__name__)
logger.debug(f"Received: {repr(data)}")
```

**Bash:**
```bash
#!/bin/bash
set -x  # Print all commands
# ... test commands ...
set +x
```

**Docker:**
```bash
# See full output
docker run -it ctf-cli 2>&1 | tee test.log

# Inspect after exit
docker logs <container_id>
```

## Load Testing

### Simple Load Test (CLI)

```bash
#!/bin/bash

echo "[*] Running load test on CLI challenge..."

docker run -d -e FLAG="test{flag}" -p 1337:1337 ctf-cli

# Send 100 concurrent requests
for i in {1..100}; do
    (echo "test{flag}" | nc -w2 localhost 1337 > /dev/null) &
done

wait
echo "[*] Load test completed"
```

### Load Test with Apache Bench (HTTP)

```bash
#!/bin/bash

docker run -d -e FLAG="test{flag}" -p 5000:5000 ctf-http

sleep 2

# Install ab if needed (in Docker container)
docker run --rm --network host httpd:latest ab -n 1000 -c 50 \
  -p <(echo '{"flag":"test{flag}"}') \
  -T 'application/json' \
  http://localhost:5000/check
```

### Load Test with Apache Bench (Alternative)

```bash
# If ab is installed locally
ab -n 1000 -c 50 \
  -H "Content-Type: application/json" \
  -p test_data.json \
  http://localhost:5000/check
```

Create `test_data.json`:
```json
{"flag":"test{flag}"}
```

### Monitor Resources During Load Test

```bash
#!/bin/bash

# Terminal 1: Run load test
for i in {1..100}; do
    (echo "test{flag}" | nc -w2 localhost 1337) &
done

# Terminal 2: Monitor (run simultaneously)
watch -n 0.5 'docker stats --no-stream'
```

## Test Checklist

Before considering a challenge production-ready:

- [ ] Builds without errors: `docker build -t ctf-cli challenge-cli/`
- [ ] Starts without crashes: `docker run ... ctf-cli`
- [ ] Accepts correct flag: Flag validation works
- [ ] Rejects incorrect flag: Wrong flags are rejected
- [ ] Handles edge cases: Whitespace, empty input, etc.
- [ ] Handles multiple connections: Concurrent requests work
- [ ] Has proper error handling: Errors are caught and reported
- [ ] Logs important events: Debug information available
- [ ] Has health checks: Health endpoint responds
- [ ] Passes load test: Can handle concurrent users
- [ ] Has documentation: README and inline comments

## Next Steps

- [DEPLOYMENT.md](DEPLOYMENT.md) - Deploy to production
- [LANGUAGE_EXAMPLES.md](LANGUAGE_EXAMPLES.md) - Code samples in different languages
- [FAQ.md](FAQ.md) - Common questions
