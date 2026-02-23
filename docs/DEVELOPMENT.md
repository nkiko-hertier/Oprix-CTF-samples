# Development Guide

This guide explains how to create, develop, and customize CTF challenges using this template.

## Table of Contents

1. [Getting Started](#getting-started)
2. [Architecture Overview](#architecture-overview)
3. [Creating a CLI Challenge](#creating-a-cli-challenge)
4. [Creating an HTTP Challenge](#creating-an-http-challenge)
5. [Choosing Your Language](#choosing-your-language)
6. [Working with the FLAG Environment Variable](#working-with-the-flag-environment-variable)
7. [Testing Your Challenge](#testing-your-challenge)
8. [Common Patterns](#common-patterns)
9. [Best Practices](#best-practices)

## Getting Started

### Understanding the Template

The template provides two challenge types:

1. **CLI Challenges** - Command-line interface via TCP sockets
   - Participants connect with `netcat` (nc)
   - Interact via text input/output
   - Simple, low-latency interaction
   - Examples: password guessing, reverse engineering, puzzle solving

2. **HTTP Challenges** - Web-based interface via RESTful API
   - Participants submit JSON via HTTP POST
   - Receive JSON responses
   - Can integrate with web frontends
   - Examples: web exploitation, API security, data analysis

### Challenge Lifecycle

```
1. Fork/Copy this repository
2. Create challenge-xxx directory
3. Implement your challenge logic
4. Create Dockerfile
5. Test locally with docker-compose
6. Deploy with environment-injected FLAG
```

## Architecture Overview

### Key Design Principles

- **Flag Injection**: Flags are NOT hardcoded. They're passed via `FLAG` environment variable at runtime
- **Port Flexibility**: Ports are configured externally via Docker, not hardcoded in code
- **Language Agnostic**: Use any language/framework you prefer
- **Containerized**: All challenges run in Docker for consistency
- **Stateless**: Challenges should not depend on persistent state between runs

### Challenge Directory Structure

Each challenge should follow this structure:

```
challenge-name/
├── main_code_file      # app.py, server.py, main.go, etc.
├── Dockerfile          # Docker image definition
├── requirements.txt    # Dependencies (if applicable)
├── README.md          # Challenge documentation
└── [optional files]
    ├── config.json    # Configuration file
    ├── data/          # Static data
    └── utils/         # Helper modules
```

## Creating a CLI Challenge

### Step 1: Create Directory

```bash
mkdir challenge-my-cli
cd challenge-my-cli
```

### Step 2: Implement Server

The server should:
1. Read `FLAG` from environment
2. Listen on `0.0.0.0` and port from `PORT` env var (or default)
3. Accept client connections
4. Validate flag submissions
5. Send appropriate responses

**Minimal Python Example:**

```python
#!/usr/bin/env python3
import socket
import os

FLAG = os.environ.get('FLAG', 'flag{default}')
PORT = int(os.environ.get('PORT', 1337))

server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
server.bind(('0.0.0.0', PORT))
server.listen(1)

print(f"Listening on port {PORT}")

while True:
    client, addr = server.accept()
    try:
        client.send(b"Enter flag: ")
        flag_input = client.recv(1024).decode().strip()
        if flag_input == FLAG:
            client.send(b"Correct!\n")
        else:
            client.send(b"Incorrect!\n")
    finally:
        client.close()
```

### Step 3: Create Dockerfile

```dockerfile
FROM python:3.9-slim

WORKDIR /app
COPY server.py .
RUN chmod +x server.py

ENV FLAG=flag{default_flag}
ENV PORT=1337

EXPOSE 1337

CMD ["python3", "server.py"]
```

### Step 4: Create requirements.txt

```
# Leave empty if using only standard library
# Or list Python packages:
# requests==2.28.1
# pycryptodome==3.15.0
```

### Step 5: Create README.md

Document your challenge with:
- Challenge description
- How to build and run
- Testing instructions
- Customization options
- Advanced modifications

See [challenge-cli/README.md](../challenge-cli/README.md) for a template.

### Step 6: Test Locally

```bash
# Build the image
docker build -t challenge-my-cli .

# Run with test flag
docker run -it -e FLAG="test{flag}" -p 1337:1337 challenge-my-cli

# In another terminal, test
echo "test{flag}" | nc localhost 1337
```

## Creating an HTTP Challenge

### Step 1: Create Directory

```bash
mkdir challenge-my-http
cd challenge-my-http
```

### Step 2: Implement Application

The application should:
1. Read `FLAG` from environment
2. Listen on `0.0.0.0` and port from `PORT` env var (or default)
3. Expose a flag validation endpoint (typically `POST /check`)
4. Accept JSON payloads with flag
5. Return JSON responses

**Minimal Flask Example:**

```python
#!/usr/bin/env python3
from flask import Flask, request, jsonify
import os

app = Flask(__name__)
FLAG = os.environ.get('FLAG', 'flag{default}')
PORT = int(os.environ.get('PORT', 5000))

@app.route('/check', methods=['POST'])
def check_flag():
    data = request.get_json()
    if data.get('flag') == FLAG:
        return jsonify({'correct': True, 'message': 'Flag is correct!'})
    return jsonify({'correct': False, 'message': 'Flag is incorrect.'})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=PORT, debug=False)
```

### Step 3: Create Dockerfile

```dockerfile
FROM python:3.9-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app.py .
RUN chmod +x app.py

ENV FLAG=flag{default_flag}
ENV PORT=5000

EXPOSE 5000

CMD ["python3", "app.py"]
```

### Step 4: Create requirements.txt

```
Flask==2.3.3
```

### Step 5: Create README.md

Document your challenge (see [challenge-http/README.md](../challenge-http/README.md) for a template).

### Step 6: Test Locally

```bash
# Build the image
docker build -t challenge-my-http .

# Run with test flag
docker run -it -e FLAG="test{flag}" -p 5000:5000 challenge-my-http

# In another terminal, test
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"test{flag}"}'
```

## Choosing Your Language

You can use any language! Here are common options:

### Python
- **Pros**: Easy to learn, great libraries, fast to develop
- **Cons**: Slower runtime, larger Docker images
- **Frameworks**: Flask, Django, FastAPI (HTTP); socket, asyncio (CLI)

### Node.js / Express
- **Pros**: Fast, async-first, large ecosystem
- **Cons**: Managing dependencies can be complex
- **Frameworks**: Express, Fastify (HTTP); Node.js net module (CLI)

### Go
- **Pros**: Fast, small binaries, great concurrency
- **Cons**: Steeper learning curve
- **Frameworks**: Gin, Echo (HTTP); net package (CLI)

### Rust
- **Pros**: Ultra-fast, memory-safe, no runtime overhead
- **Cons**: Longer compile times, complexity
- **Frameworks**: Actix, Rocket (HTTP); std::net (CLI)

### C/C++
- **Pros**: Fastest performance, minimal dependencies
- **Cons**: More complex, buffer overflow concerns
- **Use cases**: Performance-critical challenges

### Java
- **Pros**: Robust, scalable, great tooling
- **Cons**: Larger Docker images, slower startup
- **Frameworks**: Spring Boot (HTTP); Java NIO (CLI)

See [LANGUAGE_EXAMPLES.md](LANGUAGE_EXAMPLES.md) for code samples in multiple languages.

## Working with the FLAG Environment Variable

### Reading the FLAG

**Python:**
```python
import os
FLAG = os.environ.get('FLAG', 'flag{default}')
```

**Node.js:**
```javascript
const FLAG = process.env.FLAG || 'flag{default}';
```

**Go:**
```go
flag := os.Getenv("FLAG")
if flag == "" {
    flag = "flag{default}"
}
```

**Bash:**
```bash
FLAG="${FLAG:-flag{default}}"
```

### Important: Never Hardcode Flags

✗ **Wrong:**
```python
FLAG = "flag{actual_flag_12345}"
```

✓ **Right:**
```python
FLAG = os.environ.get('FLAG')
if not FLAG:
    print("ERROR: FLAG environment variable not set")
    exit(1)
```

### Testing with Different Flags

```bash
# Test with one flag
docker run -e FLAG="flag{test1}" -p 1337:1337 challenge-my-cli

# Test with another flag
docker run -e FLAG="flag{test2}" -p 1337:1337 challenge-my-cli

# Test with real flag (for CTF)
docker run -e FLAG="real{ctf_flag_xyz}" -p 1337:1337 challenge-my-cli
```

### Using .env Files

```bash
# Create .env file
cat > .env << EOF
FLAG=flag{test_flag_value}
PORT=1337
EOF

# Use with docker-compose
docker-compose up
```

## Testing Your Challenge

### Manual Testing

**CLI Challenge:**
```bash
# Test correct flag
echo "flag{test}" | nc -w1 localhost 1337

# Test incorrect flag
echo "wrong" | nc -w1 localhost 1337

# Test with timeout
timeout 5 nc -w1 localhost 1337
```

**HTTP Challenge:**
```bash
# Test correct flag
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"flag{test}"}'

# Test incorrect flag
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"wrong"}'

# Check health
curl http://localhost:5000/status
```

### Automated Testing

Create `tests/test_my_challenge.sh`:

```bash
#!/bin/bash

set -e

# Build image
docker build -t challenge-my-cli .

# Run container with test flag
docker run -d --name test-instance \
  -e FLAG="test{flag}" \
  -p 1337:1337 \
  challenge-my-cli

sleep 1

# Test correct flag
if echo "test{flag}" | nc -w1 localhost 1337 | grep -q "Correct"; then
    echo "✓ Test passed"
else
    echo "✗ Test failed"
fi

# Cleanup
docker stop test-instance
docker rm test-instance
```

Run it:
```bash
bash tests/test_my_challenge.sh
```

## Common Patterns

### Pattern 1: Simple Flag Validation

Accept input and validate exactly.

```python
submitted = input("Enter flag: ").strip()
if submitted == FLAG:
    print("Correct!")
else:
    print("Incorrect!")
```

### Pattern 2: Multiple Attempts

Allow several attempts before closing.

```python
attempts = 3
while attempts > 0:
    submitted = input(f"Enter flag ({attempts} attempts left): ").strip()
    if submitted == FLAG:
        print("Correct!")
        break
    attempts -= 1
else:
    print("Game over!")
```

### Pattern 3: Hint System

Provide hints based on input.

```python
if submitted.startswith("flag{"):
    if submitted.endswith("}"):
        print("Format is correct, try again")
    else:
        print("Add closing brace")
else:
    print("Flags start with 'flag{'")
```

### Pattern 4: Multi-part Challenge

Solve parts sequentially.

```python
# Part 1
if part1_answer == "answer1":
    print("Part 1 correct!")
    # Part 2
    if part2_answer == "answer2":
        print("Part 2 correct!")
        # Final flag
        if submitted == FLAG:
            print("All correct!")
```

### Pattern 5: Database Integration

Store attempts or scores.

```python
import sqlite3

conn = sqlite3.connect('submissions.db')
cursor = conn.cursor()

cursor.execute('INSERT INTO submissions (flag, timestamp) VALUES (?, ?)',
               (submitted, datetime.now()))
conn.commit()

if submitted == FLAG:
    cursor.execute('UPDATE submissions SET correct=1 WHERE flag=?', (submitted,))
    conn.commit()
```

## Best Practices

### 1. Error Handling

Always handle errors gracefully:

```python
try:
    client_socket.recv(1024)
except ConnectionResetError:
    print("Client disconnected")
except Exception as e:
    print(f"Error: {e}")
finally:
    client_socket.close()
```

### 2. Logging

Log important events for debugging:

```python
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

logger.info(f"Client {client_addr} submitted flag")
logger.debug(f"Comparison: '{submitted}' vs '{FLAG}'")
```

### 3. Security Considerations

- Don't log the actual FLAG
- Sanitize user input
- Use timeouts for connections
- Limit request sizes
- Implement rate limiting if needed

```python
# Log without revealing flag
logger.info(f"Submission from {client_addr} (correct: {submitted == FLAG})")

# Sanitize input
submitted = input().strip()[:256]  # Limit to 256 chars

# Timeout
socket.settimeout(10.0)
```

### 4. Performance

- Use efficient algorithms
- Consider load when designing challenges
- Test with concurrent connections

```python
from threading import Thread

def handle_client(client_socket, addr):
    # Handle single client
    pass

# Accept multiple connections
for _ in range(max_connections):
    client, addr = server.accept()
    thread = Thread(target=handle_client, args=(client, addr))
    thread.daemon = True
    thread.start()
```

### 5. Documentation

- Document challenge objective
- Explain hints and help
- Provide examples
- List dependencies

```markdown
# Challenge Name

## Objective
[Brief description of what players need to do]

## Hints
- [Hint 1]
- [Hint 2]

## Example
[Show example input/output]

## Technology Stack
- Python 3.9
- Flask 2.3.3
```

### 6. Testing at Scale

Before deploying to a real CTF:

```bash
# Test with many concurrent connections
for i in {1..100}; do
    echo "flag{test}" | nc localhost 1337 &
done
wait

# Monitor resource usage
docker stats challenge-my-cli
```

### 7. Version Control

```bash
# Initialize git (if not already)
git init

# Add relevant files
git add challenge-my-http/
git add tests/test_my_http.sh
git add README.md

# Ignore sensitive files
echo "FLAG=*" >> .gitignore
echo "*.db" >> .gitignore

# Commit
git commit -m "Add my-http challenge"
```

## Next Steps

- [TESTING.md](TESTING.md) - Comprehensive testing strategies
- [DEPLOYMENT.md](DEPLOYMENT.md) - Deploying to production
- [LANGUAGE_EXAMPLES.md](LANGUAGE_EXAMPLES.md) - Code examples in multiple languages
- [FAQ.md](FAQ.md) - Common questions and troubleshooting
