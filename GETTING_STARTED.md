# Getting Started

Welcome to the CTF Challenge Template! This guide will help you get up and running quickly.

## Choose Your Path

### I want to...

**Run the sample challenges immediately**
→ Go to [QUICKSTART.md](QUICKSTART.md) (5 minutes)

**Create my own challenge**
→ Read [DEVELOPMENT.md](docs/DEVELOPMENT.md) (30 minutes)

**Deploy to production**
→ Follow [DEPLOYMENT.md](docs/DEPLOYMENT.md) (varies)

**Find answers to common questions**
→ Check [FAQ.md](docs/FAQ.md)

**Understand the full project**
→ Read [README.md](README.md)

---

## Quick Navigation

### Documentation by Topic

| Topic | Resource | Time |
|-------|----------|------|
| First time setup | [SETUP.md](docs/SETUP.md) | 15 min |
| Running samples | [QUICKSTART.md](QUICKSTART.md) | 5 min |
| Creating challenges | [DEVELOPMENT.md](docs/DEVELOPMENT.md) | 30 min |
| Testing | [TESTING.md](docs/TESTING.md) | 20 min |
| Deployment | [DEPLOYMENT.md](docs/DEPLOYMENT.md) | 20 min |
| Code examples | [LANGUAGE_EXAMPLES.md](docs/LANGUAGE_EXAMPLES.md) | 10 min |
| Questions answered | [FAQ.md](docs/FAQ.md) | varies |

### Challenge Documentation

| Challenge | Language | Type | File |
|-----------|----------|------|------|
| CLI Example | Python | TCP Socket | [challenge-cli/README.md](challenge-cli/README.md) |
| HTTP Example | Python/Flask | RESTful API | [challenge-http/README.md](challenge-http/README.md) |

### Project Files

| File | Purpose |
|------|---------|
| [README.md](README.md) | Full project overview |
| [QUICKSTART.md](QUICKSTART.md) | 5-minute setup |
| [Makefile](Makefile) | Build/test shortcuts |
| [docker-compose.yml](docker-compose.yml) | Local environment |
| [LICENSE](LICENSE) | MIT License |

---

## The Fastest Path (5 Minutes)

```bash
# 1. Clone
git clone https://github.com/yourusername/ctf-challenge-template.git
cd ctf-challenge-template

# 2. Build
make build-all

# 3. Start
docker-compose up

# 4. Test (in new terminal)
echo "flag{dev_cli_test_flag}" | nc localhost 1337
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"flag{dev_http_test_flag}"}'
```

Done! Both sample challenges are running and tested.

---

## Common Tasks

### Build Docker Images

```bash
make build-all              # Build both
make build-cli              # Build just CLI
make build-http             # Build just HTTP
```

### Run Challenges Locally

```bash
docker-compose up           # Both at once
make run-cli                # Just CLI
make run-http               # Just HTTP
```

### Run Tests

```bash
make test-all               # Test both
make test-cli               # Test just CLI
make test-http              # Test just HTTP
bash tests/validate.sh      # Validate repo structure
```

### Create Your Own Challenge

1. Copy a template directory: `cp -r challenge-http challenge-my-challenge`
2. Update the code for your challenge
3. Test locally with Docker
4. Deploy when ready

See [DEVELOPMENT.md](docs/DEVELOPMENT.md) for detailed instructions.

---

## Need Help?

**Getting started?**
- Read [QUICKSTART.md](QUICKSTART.md) or [SETUP.md](docs/SETUP.md)

**Creating a challenge?**
- See [DEVELOPMENT.md](docs/DEVELOPMENT.md)
- Check [LANGUAGE_EXAMPLES.md](docs/LANGUAGE_EXAMPLES.md) for code samples

**Testing your challenge?**
- Review [TESTING.md](docs/TESTING.md)
- Look at provided test scripts in `tests/`

**Deploying to production?**
- Follow [DEPLOYMENT.md](docs/DEPLOYMENT.md)
- Check [FAQ.md](docs/FAQ.md) for platform-specific guidance

**Troubleshooting?**
- Check [FAQ.md](docs/FAQ.md)
- Review error messages in [docs/](docs/)

**Contributing improvements?**
- Read [CONTRIBUTORS.md](CONTRIBUTORS.md)

---

## Directory Structure

```
Your local copy
├── challenge-cli/         ← CLI challenge example
├── challenge-http/        ← HTTP challenge example
├── docs/                  ← Detailed documentation
├── tests/                 ← Test scripts
├── Makefile              ← Build shortcuts
├── docker-compose.yml    ← Local environment
├── README.md             ← Full overview
├── QUICKSTART.md         ← 5-minute guide (you are here)
└── GETTING_STARTED.md    ← This file
```

---

## Key Concepts

### Flag Injection
Flags are passed via environment variables at runtime:
```bash
docker run -e FLAG="flag{my_flag}" -p 1337:1337 ctf-cli
```

### Port Configuration
Ports are configurable externally:
```bash
docker run -e FLAG="test" -e PORT=2000 -p 2000:2000 ctf-cli
```

### Language Flexibility
You can use any language - examples provided in Python, Node.js, Go, Rust, and Java.

### Docker-First
All challenges run in Docker for consistency and easy deployment.

---

## Example Workflow

### 1. Local Development
```bash
docker-compose up           # Start both challenges
# Edit code locally
docker build -t ctf-cli .   # Rebuild if changes made
docker-compose up           # Restart
```

### 2. Testing
```bash
make test-all               # Run automated tests
# Or test manually
echo "flag{test}" | nc localhost 1337
```

### 3. Deployment
```bash
docker build -t myregistry/ctf-cli .
docker push myregistry/ctf-cli
docker run -e FLAG="real{flag}" myregistry/ctf-cli
```

---

## What's Included

✓ Two fully-functional sample challenges
✓ Complete Docker setup
✓ Comprehensive documentation
✓ Automated test scripts
✓ Makefile for convenience
✓ docker-compose for local dev
✓ Examples in 6+ programming languages
✓ Deployment guides for all major platforms
✓ Security best practices
✓ MIT License for open use

---

## Next Steps

1. **Try it now**: [QUICKSTART.md](QUICKSTART.md) (5 min)
2. **Learn more**: [README.md](README.md) (10 min)
3. **Create your first challenge**: [DEVELOPMENT.md](docs/DEVELOPMENT.md) (30 min)
4. **Deploy to production**: [DEPLOYMENT.md](docs/DEPLOYMENT.md) (varies)

---

## Questions?

- **Quick questions**: Check [FAQ.md](docs/FAQ.md)
- **Setup issues**: See [SETUP.md](docs/SETUP.md) troubleshooting
- **Challenge creation**: Review [DEVELOPMENT.md](docs/DEVELOPMENT.md)
- **Deployment help**: Read [DEPLOYMENT.md](docs/DEPLOYMENT.md)
- **Everything else**: Check [README.md](README.md)

---

**Welcome! Happy challenge creating!**
