# Quick Start Guide

Get the CTF Challenge Template running in 5 minutes.

## Prerequisites

- Docker installed (`docker --version`)
- netcat (optional, for CLI testing): `nc`
- curl (optional, for HTTP testing): `curl`

## 1. Clone the Repository

```bash
git clone https://github.com/yourusername/ctf-challenge-template.git
cd ctf-challenge-template
```

## 2. Build the Challenges

```bash
make build-all
```

Or manually:
```bash
docker build -t ctf-cli challenge-cli/
docker build -t ctf-http challenge-http/
```

## 3. Run the Challenges

### Option A: Using docker-compose (Easiest)

```bash
docker-compose up
```

### Option B: Using Makefile

```bash
# Terminal 1: Run CLI challenge
make run-cli

# Terminal 2: Run HTTP challenge
make run-http
```

### Option C: Manual Docker

```bash
# Terminal 1: CLI challenge
docker run -it -e FLAG="flag{demo}" -p 1337:1337 ctf-cli

# Terminal 2: HTTP challenge
docker run -it -e FLAG="flag{demo}" -p 5000:5000 ctf-http
```

## 4. Test the Challenges

### CLI Challenge

In a new terminal:
```bash
echo "flag{demo}" | nc localhost 1337
# Expected: "Correct! You've captured the flag."
```

### HTTP Challenge

In a new terminal:
```bash
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"flag{demo}"}'
# Expected: {"correct": true, "message": "Congratulations! You captured the flag!"}
```

## 5. Explore the Template

- **Challenge Samples**: `challenge-cli/` and `challenge-http/`
- **Documentation**: `docs/` directory
- **Test Scripts**: `tests/` directory
- **Build Configuration**: `Makefile`, `docker-compose.yml`

## Next Steps

- Read [README.md](README.md) for full overview
- Follow [SETUP.md](docs/SETUP.md) for detailed setup
- Learn challenge creation in [DEVELOPMENT.md](docs/DEVELOPMENT.md)
- See [LANGUAGE_EXAMPLES.md](docs/LANGUAGE_EXAMPLES.md) for code samples in multiple languages

## Common Tasks

### Create a New Challenge

```bash
mkdir challenge-my-new-challenge
cd challenge-my-new-challenge
# Create: app.py, Dockerfile, requirements.txt, README.md
```

### Run Automated Tests

```bash
make test-all
# Or individually:
make test-cli
make test-http
```

### Clean Up

```bash
make clean
# Or:
docker-compose down
```

### Change the Flag

Set the `FLAG` environment variable:
```bash
docker run -it -e FLAG="flag{my_custom_flag}" -p 1337:1337 ctf-cli
```

## Troubleshooting

**Docker daemon not running?**
```bash
# macOS
open /Applications/Docker.app

# Linux
sudo systemctl start docker
```

**Port already in use?**
```bash
docker run -e FLAG="flag{test}" -p 2000:1337 ctf-cli
```

**Want to see logs?**
```bash
docker-compose logs -f
# or
docker logs -f <container_name>
```

## File Structure

```
ctf-challenge-template/
├── challenge-cli/          # TCP socket challenge
├── challenge-http/         # Flask HTTP challenge
├── docs/                   # Documentation
│   ├── SETUP.md
│   ├── DEVELOPMENT.md
│   ├── TESTING.md
│   └── DEPLOYMENT.md
├── tests/                  # Test scripts
├── docker-compose.yml      # Local dev environment
├── Makefile                # Build shortcuts
└── README.md               # Full documentation
```

## Key Files to Understand

1. **challenge-cli/server.py** - TCP socket server implementation
2. **challenge-http/app.py** - Flask HTTP application
3. **Dockerfile** - Container configuration
4. **docs/DEVELOPMENT.md** - How to create your own challenges

## Useful Makefile Commands

```bash
make help              # Show all available commands
make build-all        # Build both images
make test-all         # Run all tests
make up               # Start docker-compose
make down             # Stop docker-compose
make clean            # Remove images/containers
```

## Get Help

- Check [FAQ.md](docs/FAQ.md) for common questions
- Review documentation in `docs/` directory
- Look at challenge-specific README files
- Check [CONTRIBUTORS.md](CONTRIBUTORS.md) if you want to contribute

---

**Ready to create your own challenges?** Start with [DEVELOPMENT.md](docs/DEVELOPMENT.md)
