# HTTP Challenge - Flask Application

A simple Flask application that exposes HTTP endpoints for flag validation. Participants interact with the challenge via HTTP POST requests containing JSON payloads.

## Challenge Overview

This challenge demonstrates an **HTTP-based** CTF challenge. Participants:
1. Discover the challenge endpoint (usually documented or found through reconnaissance)
2. Submit a flag via JSON POST request to `/check`
3. Receive a JSON response indicating success or failure

## How It Works

1. Server runs on port 5000 (configurable via `PORT` env var)
2. Endpoints available:
   - `GET /` - Welcome page with instructions
   - `POST /check` - Flag validation endpoint
   - `GET /status` - Health check endpoint
3. Client submits JSON: `{"flag": "flag{example}"}`
4. Server validates the flag and responds with JSON result

## Challenge Code

**File**: `app.py`

The application:
- Reads the flag from the `FLAG` environment variable at startup
- Exposes three HTTP endpoints
- Validates JSON format and required fields
- Compares submitted flags (trimmed) with the actual flag
- Returns JSON responses with clear success/failure messages

## Build and Run

### Using Docker (Recommended)

```bash
# Build the image
docker build -t ctf-http .

# Run with a test flag
docker run -it -e FLAG="flag{test_flag_123}" -p 5000:5000 ctf-http

# In another terminal, test it
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"flag{test_flag_123}"}'
```

### Local Development (Python 3.6+)

```bash
# Install dependencies
pip install -r requirements.txt

# Run locally
FLAG="flag{test_flag_123}" python3 app.py

# In another terminal, test it
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"flag{test_flag_123}"}'
```

## Testing

### Manual Test

```bash
# Start server (in one terminal)
docker run -it -e FLAG="flag{test123}" -p 5000:5000 ctf-http

# Get instructions (in another terminal)
curl http://localhost:5000/

# Test with correct flag
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"flag{test123}"}'
# Response: {"correct": true, "message": "Congratulations! You captured the flag!"}

# Test with incorrect flag
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"wrong"}'
# Response: {"correct": false, "message": "Flag is incorrect. Try again."}

# Check health status
curl http://localhost:5000/status
```

### Using the Test Script

```bash
# From repository root
bash tests/test_http.sh
```

## API Endpoints

### GET /

Welcome page with challenge instructions.

**Response:**
```json
{
  "message": "Welcome to the CTF Challenge!",
  "instructions": "Submit your flag to the /check endpoint",
  "endpoint": "POST /check",
  "format": {"flag": "your_flag_here"},
  "example": {
    "method": "POST",
    "url": "http://localhost:5000/check",
    "headers": {"Content-Type": "application/json"},
    "body": {"flag": "flag{example}"},
    "response_success": {"correct": true, "message": "Flag is correct!"},
    "response_failure": {"correct": false, "message": "Flag is incorrect."}
  }
}
```

### POST /check

Validate a flag submission.

**Request:**
```json
{
  "flag": "your_flag_here"
}
```

**Response (Success):**
```json
{
  "correct": true,
  "message": "Congratulations! You captured the flag!"
}
```

**Response (Failure):**
```json
{
  "correct": false,
  "message": "Flag is incorrect. Try again."
}
```

**Response (Missing Field):**
```json
{
  "correct": false,
  "message": "Missing \"flag\" field in request body"
}
```

### GET /status

Health check endpoint for monitoring and load balancers.

**Response:**
```json
{
  "status": "running",
  "challenge": "HTTP Flag Submission",
  "endpoints": ["GET /", "POST /check", "GET /status"]
}
```

## Customization

To modify this challenge:

1. **Change the port**: Set `PORT` environment variable
   ```bash
   docker run -e FLAG="flag{x}" -e PORT=8080 -p 8080:8080 ctf-http
   ```

2. **Add validation logic**: Modify the `check_flag()` function in `app.py`
   ```python
   # Example: Require prefix
   if not submitted_flag.startswith('flag{'):
       return jsonify({'correct': False, 'message': 'Invalid format'}), 200
   ```

3. **Change response messages**: Customize JSON messages
   ```python
   return jsonify({
       'correct': True,
       'message': 'You are a champion!',
       'extra_info': 'This is extra data'
   }), 200
   ```

4. **Add additional endpoints**: Create new challenge endpoints
   ```python
   @app.route('/hint', methods=['GET'])
   def get_hint():
       return jsonify({'hint': 'The flag starts with "flag{"}), 200
   ```

## Challenge Ideas

Here are some variations you can implement:

- **Multi-step challenges**: Require solving multiple endpoints to get the flag
- **Hint system**: Provide hints via `/hint` endpoint based on difficulty
- **Leaderboards**: Track fastest solves and attempts
- **Progress tracking**: Remember which solvers have completed the challenge
- **Dynamic flags**: Generate different flags per player or time window
- **Web UI**: Add HTML forms instead of just API endpoints
- **Authentication**: Require login before flag submission
- **Rate limiting**: Limit flag submission attempts per IP/user
- **Obfuscation**: Encode flags or hide them in responses

## Deployment

### Docker Registry

```bash
# Build and tag
docker build -t myregistry/ctf-http:v1.0 .

# Push to registry
docker push myregistry/ctf-http:v1.0

# Run from registry
docker run -e FLAG="real{flag}" -p 5000:5000 myregistry/ctf-http:v1.0
```

### With docker-compose

Use the `docker-compose.yml` at the repository root to run this challenge alongside others.

### Production Deployment

For production, use a proper WSGI server:

```bash
# Using Gunicorn
pip install gunicorn
gunicorn -w 4 -b 0.0.0.0:5000 app:app

# In Dockerfile:
RUN pip install gunicorn
CMD ["gunicorn", "-w", "4", "-b", "0.0.0.0:5000", "app:app"]
```

## Environment Variables

- `FLAG` - The flag to validate (default: `flag{default_flag}`)
- `PORT` - Port to listen on (default: `5000`)

## Common Issues

**Port already in use**
```bash
# Find and kill process on port 5000
lsof -i :5000 | grep LISTEN | awk '{print $2}' | xargs kill -9
```

**Connection refused**
- Ensure container is running: `docker ps`
- Verify port mapping: `docker port <container_id>`
- Check firewall settings

**JSON parsing errors**
- Ensure Content-Type header is `application/json`
- Verify JSON is valid (use online validators)
- Check for encoding issues (UTF-8)

**Flag not being recognized**
- Ensure flag string matches exactly (no extra whitespace)
- Check for encoding issues
- Verify environment variable is set

## Advanced Modifications

### Add Rate Limiting

```python
from flask_limiter import Limiter
from flask_limiter.util import get_remote_address

limiter = Limiter(app=app, key_func=get_remote_address)

@app.route('/check', methods=['POST'])
@limiter.limit("10 per minute")
def check_flag():
    # ... existing code
```

### Add CORS Support

```python
from flask_cors import CORS

CORS(app)
```

### Add Logging

```python
import logging

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

@app.route('/check', methods=['POST'])
def check_flag():
    logger.info(f"Flag submission from {request.remote_addr}")
    # ... rest of code
```

### Add Database Integration

```python
from flask_sqlalchemy import SQLAlchemy

app.config['SQLALCHEMY_DATABASE_URI'] = 'sqlite:///ctf.db'
db = SQLAlchemy(app)

class Submission(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    flag = db.Column(db.String(255))
    timestamp = db.Column(db.DateTime, default=datetime.now)

@app.route('/check', methods=['POST'])
def check_flag():
    data = request.get_json()
    submission = Submission(flag=data['flag'])
    db.session.add(submission)
    db.session.commit()
    # ... validation code
```

## Resources

- [Flask Documentation](https://flask.palletsprojects.com/)
- [Flask REST APIs](https://flask-restful.readthedocs.io/)
- [Docker and Flask](https://docs.docker.com/language/python/)
- [HTTP Status Codes](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status)

## Next Steps

- Review [DEVELOPMENT.md](../docs/DEVELOPMENT.md) to create your own challenges
- Check [TESTING.md](../docs/TESTING.md) for comprehensive testing strategies
- See [DEPLOYMENT.md](../docs/DEPLOYMENT.md) for production deployment options
