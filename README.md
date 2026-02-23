# CTF Challenge Template Repository

A comprehensive template for creating and deploying Capture-The-Flag (CTF) challenges. This repository provides a complete framework for challenge creators to build, test, and deploy challenges in any programming language.

## What is This?

This template simplifies CTF challenge creation by providing:

- **Two sample challenges** demonstrating CLI (netcat-based) and HTTP-based challenge patterns
- **Docker containerization** for consistent, portable deployments
- **Flexible flag injection** via environment variables at runtime (not hardcoded)
- **Comprehensive documentation** covering development, testing, and deployment
- **Language-agnostic design** — the examples are Python Flask, but you can use any language/framework

## Key Features

- **CLI Challenge**: TCP socket server accepting netcat connections
- **HTTP Challenge**: RESTful API with JSON endpoints
- **Environment-based configuration**: Flags and ports managed externally via Docker
- **Test infrastructure**: Automated test scripts for validation
- **Makefile shortcuts**: Build, run, and test with simple commands
- **docker-compose support**: One-command local development setup

## Quick Start

### Prerequisites

- Docker and Docker Compose
- `nc` (netcat) - for testing CLI challenges
- `curl` - for testing HTTP challenges
- `bash` - for running test scripts

### Clone and Setup

```bash
# Clone this template
git clone <repository-url> my-ctf-challenges
cd my-ctf-challenges

# Build all challenges
make build-all

# Run both with docker-compose
docker-compose up

# In another terminal, test the challenges
make test-all
```

### Testing Individual Challenges

**Test CLI Challenge:**
```bash
# Start the CLI server with a test flag
docker run -it -e FLAG="flag{test_cli_challenge}" -p 1337:1337 ctf-cli

# In another terminal, connect with netcat
echo "flag{test_cli_challenge}" | nc localhost 1337
```

**Test HTTP Challenge:**
```bash
# Start the HTTP server with a test flag
docker run -it -e FLAG="flag{test_http_challenge}" -p 5000:5000 ctf-http

# In another terminal, submit a flag
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"flag{test_http_challenge}"}'
```

## Repository Structure

```
ctf-challenge-template/
├── challenge-cli/              # TCP socket challenge (netcat-based)
│   ├── server.py               # Main server implementation
│   ├── Dockerfile              # Docker image definition
│   ├── requirements.txt         # Python dependencies
│   └── README.md               # Challenge-specific documentation
├── challenge-http/             # HTTP challenge (Flask-based)
│   ├── app.py                  # Flask application
│   ├── Dockerfile              # Docker image definition
│   ├── requirements.txt         # Python dependencies
│   └── README.md               # Challenge-specific documentation
├── docs/                       # Comprehensive documentation
│   ├── SETUP.md                # Environment setup and prerequisites
│   ├── DEVELOPMENT.md          # Creating custom challenges
│   ├── TESTING.md              # Testing procedures and strategies
│   ├── DEPLOYMENT.md           # Production deployment guide
│   ├── LANGUAGE_EXAMPLES.md    # Code examples in multiple languages
│   └── FAQ.md                  # Common questions and troubleshooting
├── tests/                      # Test scripts
│   ├── test_cli.sh             # CLI challenge automated test
│   ├── test_http.sh            # HTTP challenge automated test
│   └── validate.sh             # General validation script
├── docker-compose.yml          # Local development environment
├── Makefile                    # Build and test shortcuts
├── .gitignore                  # Git ignore patterns
└── LICENSE                     # MIT License

```

## Documentation Guide

Start here based on your needs:

- **[SETUP.md](docs/SETUP.md)** — Prerequisites and environment setup
- **[DEVELOPMENT.md](docs/DEVELOPMENT.md)** — How to create your own challenges
- **[TESTING.md](docs/TESTING.md)** — Testing and validation procedures
- **[DEPLOYMENT.md](docs/DEPLOYMENT.md)** — Deploying to production and CTF platforms
- **[LANGUAGE_EXAMPLES.md](docs/LANGUAGE_EXAMPLES.md)** — Examples in Node.js, Go, Rust, and more
- **[FAQ.md](docs/FAQ.md)** — Common questions and troubleshooting

## Important: Flag Injection

This template uses **environment variable-based flag injection**:

```bash
# Flags are NOT hardcoded in your challenge code
# Instead, read them from the environment at runtime:

docker run -e FLAG="real{flag_here}" -p 1337:1337 ctf-cli
```

This approach:
- Keeps flags out of your codebase
- Works seamlessly with CTF platforms (CTFd, FBCTF, etc.)
- Supports different flags across environments (dev, staging, production)
- Enables automated flag distribution at scale

## Makefile Commands

```bash
make build-cli          # Build CLI challenge image
make build-http         # Build HTTP challenge image
make build-all          # Build both images

make run-cli            # Run CLI challenge interactively
make run-http           # Run HTTP challenge interactively

make test-cli           # Test CLI challenge
make test-http          # Test HTTP challenge
make test-all           # Test both challenges

make up                 # Start docker-compose environment
make down               # Stop docker-compose environment
make clean              # Remove images and containers
```

## Creating Your Own Challenge

This template is designed for easy customization:

1. **Copy a challenge directory** (e.g., `challenge-cli` or `challenge-http`)
2. **Modify the code** to implement your challenge logic
3. **Update the Dockerfile** if using a different language
4. **Test locally** with `docker build` and `docker run`
5. **Deploy** with your flag via environment variable

See [DEVELOPMENT.md](docs/DEVELOPMENT.md) for detailed guidelines.

## Language Flexibility

The provided examples use Python and Flask, but **you can use any language or framework**:

- **HTTP challenges**: Express (Node.js), Django (Python), Go, Rust, Ruby, Java, etc.
- **CLI challenges**: Netcat-based, WebSocket, gRPC, or custom protocols
- **Databases**: PostgreSQL, MongoDB, Redis, SQLite — whatever your challenge needs

See [LANGUAGE_EXAMPLES.md](docs/LANGUAGE_EXAMPLES.md) for code snippets in multiple languages.

## Testing Your Challenge

Use the provided test scripts or test manually:

```bash
# Manual CLI test
echo "your_flag_here" | nc localhost 1337

# Manual HTTP test
curl -X POST http://localhost:5000/check \
  -H "Content-Type: application/json" \
  -d '{"flag":"your_flag_here"}'

# Automated test
bash tests/test_cli.sh
bash tests/test_http.sh
```

## Deployment Options

- **Docker registry**: Push images to Docker Hub, ECR, or private registry
- **CTF platforms**: Integrate with CTFd, FBCTF, or custom platforms
- **Kubernetes**: Deploy with Helm or custom manifests
- **Cloud**: Deploy to AWS, GCP, Azure, or DigitalOcean

See [DEPLOYMENT.md](docs/DEPLOYMENT.md) for detailed instructions.

## Best Practices

- Always test your challenge with the exact flag that will be injected
- Use version tags for your Docker images
- Document any special requirements or hints
- Consider challenge difficulty and time expectations
- Provide clear error messages for debugging
- Keep dependencies minimal for faster builds

## Support and Issues

- Check [FAQ.md](docs/FAQ.md) for common questions
- Review documentation in `docs/` directory
- Consult challenge-specific README files

## License

MIT License - See [LICENSE](LICENSE) file for details.

## Contributing

Contributions are welcome! To improve this template:

1. Fork the repository
2. Create a feature branch
3. Make your improvements
4. Submit a pull request

## Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [CTFd Platform](https://ctfd.io/)
- [FBCTF Platform](https://fbctf.com/)

---

**Ready to create your first challenge?** Start with [SETUP.md](docs/SETUP.md) and then read [DEVELOPMENT.md](docs/DEVELOPMENT.md).
