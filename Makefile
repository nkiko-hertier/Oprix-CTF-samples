# CTF Challenge Template Makefile
# Convenient shortcuts for building, testing, and running challenges

.PHONY: help build-cli build-http build-all run-cli run-http test-cli test-http test-all up down clean

# Default target
help:
	@echo "CTF Challenge Template - Makefile Commands"
	@echo ""
	@echo "Build Targets:"
	@echo "  make build-cli         Build CLI challenge image"
	@echo "  make build-http        Build HTTP challenge image"
	@echo "  make build-all         Build both challenge images"
	@echo ""
	@echo "Run Targets (interactive):"
	@echo "  make run-cli           Run CLI challenge with test flag"
	@echo "  make run-http          Run HTTP challenge with test flag"
	@echo ""
	@echo "Test Targets:"
	@echo "  make test-cli          Automated test for CLI challenge"
	@echo "  make test-http         Automated test for HTTP challenge"
	@echo "  make test-all          Automated tests for both challenges"
	@echo ""
	@echo "Docker Compose Targets:"
	@echo "  make up                Start all services with docker-compose"
	@echo "  make down              Stop all services"
	@echo "  make logs              Show docker-compose logs"
	@echo ""
	@echo "Cleanup:"
	@echo "  make clean             Remove images and containers"
	@echo ""

# Build targets
build-cli:
	@echo "[*] Building CLI challenge..."
	docker build -t ctf-cli challenge-cli/
	@echo "[+] CLI challenge built successfully"

build-http:
	@echo "[*] Building HTTP challenge..."
	docker build -t ctf-http challenge-http/
	@echo "[+] HTTP challenge built successfully"

build-all: build-cli build-http
	@echo "[+] All challenges built successfully"

# Run targets (interactive)
run-cli: build-cli
	@echo "[*] Running CLI challenge with flag: flag{example_cli}"
	docker run -it -e FLAG="flag{example_cli}" -p 1337:1337 --rm ctf-cli

run-http: build-http
	@echo "[*] Running HTTP challenge with flag: flag{example_http}"
	docker run -it -e FLAG="flag{example_http}" -p 5000:5000 --rm ctf-http

# Test targets
test-cli: build-cli
	@echo "[*] Running CLI challenge tests..."
	bash tests/test_cli.sh

test-http: build-http
	@echo "[*] Running HTTP challenge tests..."
	bash tests/test_http.sh

test-all: test-cli test-http
	@echo "[+] All tests completed"

# Docker Compose targets
up:
	@echo "[*] Starting services with docker-compose..."
	docker-compose up

down:
	@echo "[*] Stopping services..."
	docker-compose down

logs:
	docker-compose logs -f

# Cleanup target
clean:
	@echo "[*] Cleaning up Docker images and containers..."
	docker-compose down 2>/dev/null || true
	docker rmi ctf-cli ctf-http 2>/dev/null || true
	@echo "[+] Cleanup complete"

# Development targets (advanced)
.PHONY: lint format shell-cli shell-http

lint:
	@echo "[*] Linting Python code..."
	@for dir in challenge-cli challenge-http; do \
		if [ -f "$$dir/*.py" ]; then \
			echo "Checking $$dir..."; \
			python3 -m py_compile $$dir/*.py || true; \
		fi; \
	done

shell-cli: build-cli
	@echo "[*] Opening shell in CLI container..."
	docker run -it -e FLAG="test" --rm ctf-cli /bin/bash

shell-http: build-http
	@echo "[*] Opening shell in HTTP container..."
	docker run -it -e FLAG="test" --rm ctf-http /bin/bash
