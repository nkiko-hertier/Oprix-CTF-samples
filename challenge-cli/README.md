# CLI Challenge - TCP Socket Server

A simple TCP socket server challenge that accepts netcat connections and validates flag submissions.

## Challenge Overview

This challenge demonstrates a **command-line interface (CLI)** based on TCP sockets. Participants connect using `netcat` (nc), receive a prompt, and submit their flag as plain text input.

## How It Works

1. Server listens on port 1337 (configurable via `PORT` env var)
2. Client connects via netcat: `nc <host> 1337`
3. Server sends: `"Welcome to the CTF Challenge!\nEnter the flag: "`
4. Client types their flag and presses Enter
5. Server validates the flag and responds with success or failure

## Challenge Code

**File**: `server.py`

The server:
- Reads the flag from the `FLAG` environment variable at startup
- Listens on `HOST:PORT` (default `0.0.0.0:1337`)
- Handles multiple concurrent connections using threading
- Compares submitted flags (trimmed) with the actual flag
- Sends appropriate success/failure messages

## Build and Run

### Using Docker (Recommended)

```bash
# Build the image
docker build -t ctf-cli .

# Run with a test flag
docker run -it -e FLAG="flag{test_flag_123}" -p 1337:1337 ctf-cli

# In another terminal, test it
echo "flag{test_flag_123}" | nc localhost 1337
```

### Local Development (Python 3.6+)

```bash
# Run locally (requires no external dependencies)
FLAG="flag{test_flag_123}" python3 server.py

# In another terminal, test it
echo "flag{test_flag_123}" | nc localhost 1337
```

## Testing

### Manual Test

```bash
# Start server (in one terminal)
docker run -it -e FLAG="flag{test123}" -p 1337:1337 ctf-cli

# Test with correct flag (in another terminal)
echo "flag{test123}" | nc localhost 1337
# Expected output: Correct! You've captured the flag.

# Test with incorrect flag
echo "wrong_flag" | nc localhost 1337
# Expected output: Incorrect. Try again.
```

### Using the Test Script

```bash
# From repository root
bash tests/test_cli.sh
```

## Customization

To modify this challenge:

1. **Change the port**: Set `PORT` environment variable
   ```bash
   docker run -e FLAG="flag{x}" -e PORT=2000 -p 2000:2000 ctf-cli
   ```

2. **Add validation logic**: Modify the `handle_client()` function in `server.py`
   ```python
   # Example: Add case-insensitive comparison
   if submitted_flag.lower() == FLAG.lower():
   ```

3. **Change the prompt**: Modify the `welcome_msg` in `handle_client()`
   ```python
   welcome_msg = b"What's the magic word? "
   ```

4. **Add additional processing**: Add logic before flag comparison
   ```python
   # Example: Decode base64 or ROT13
   import base64
   decoded = base64.b64decode(submitted_flag).decode('utf-8')
   ```

## Challenge Ideas

Here are some variations you can implement:

- **ROT13/Caesar Cipher**: Require players to submit base64/ROT13 encoded flags
- **Multi-step verification**: Ask multiple questions before validating the flag
- **Hint system**: Offer hints based on the challenge difficulty
- **Timed challenges**: Impose time limits on submissions
- **Pattern matching**: Accept variations of the flag (regex patterns)
- **Database integration**: Store attempt counts or scores

## Deployment

### Docker Registry

```bash
# Build and tag
docker build -t myregistry/ctf-cli:v1.0 .

# Push to registry
docker push myregistry/ctf-cli:v1.0

# Run from registry
docker run -e FLAG="real{flag}" -p 1337:1337 myregistry/ctf-cli:v1.0
```

### With docker-compose

Use the `docker-compose.yml` at the repository root to run this challenge alongside others.

## Environment Variables

- `FLAG` - The flag to validate (default: `flag{default_flag}`)
- `PORT` - Port to listen on (default: `1337`)

## Common Issues

**Port already in use**
```bash
# Kill process on port 1337
lsof -i :1337 | grep LISTEN | awk '{print $2}' | xargs kill -9
```

**Connection refused**
- Ensure container is running: `docker ps`
- Verify port mapping: `docker port <container_id>`
- Check firewall settings

**Flag not being recognized**
- Ensure flag string matches exactly (no extra whitespace)
- Check for encoding issues (UTF-8)
- Verify environment variable is set: `docker run --env-file=.env ...`

## Advanced Modifications

### Add Authentication

```python
import hashlib

def verify_password(password, expected_hash):
    return hashlib.sha256(password.encode()).hexdigest() == expected_hash

# In handle_client:
password_input = client_socket.recv(1024).decode().strip()
if verify_password(password_input, EXPECTED_HASH):
    # proceed to flag validation
```

### Add Logging

```python
import logging

logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(message)s')
logging.info(f"Client {client_address} submitted: {submitted_flag[:10]}...")
```

### Add Rate Limiting

```python
from collections import defaultdict
from time import time

rate_limit = defaultdict(list)

def check_rate_limit(client_address, max_attempts=5, window=60):
    now = time()
    rate_limit[client_address] = [t for t in rate_limit[client_address] if now - t < window]
    if len(rate_limit[client_address]) >= max_attempts:
        return False
    rate_limit[client_address].append(now)
    return True
```

## Resources

- [Python Socket Programming](https://docs.python.org/3/library/socket.html)
- [Threading in Python](https://docs.python.org/3/library/threading.html)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)

## Next Steps

- Review [DEVELOPMENT.md](../docs/DEVELOPMENT.md) to create your own challenges
- Check [TESTING.md](../docs/TESTING.md) for comprehensive testing strategies
- See [DEPLOYMENT.md](../docs/DEPLOYMENT.md) for production deployment options
