#!/bin/bash
# Validation script for CTF Challenge Template
# Checks repository structure and basic requirements

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ERRORS=0
WARNINGS=0

print_header() {
    echo -e "${YELLOW}=== $1 ===${NC}"
}

check_file() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✓${NC} $1"
    else
        echo -e "${RED}✗${NC} $1 (MISSING)"
        ERRORS=$((ERRORS + 1))
    fi
}

check_directory() {
    if [ -d "$1" ]; then
        echo -e "${GREEN}✓${NC} $1/"
    else
        echo -e "${RED}✗${NC} $1/ (MISSING)"
        ERRORS=$((ERRORS + 1))
    fi
}

check_command() {
    if command -v "$1" &> /dev/null; then
        echo -e "${GREEN}✓${NC} $1"
    else
        echo -e "${YELLOW}⚠${NC} $1 (not found - may be needed for testing)"
        WARNINGS=$((WARNINGS + 1))
    fi
}

print_header "Repository Structure"

# Check main directories
check_directory "challenge-cli"
check_directory "challenge-http"
check_directory "docs"
check_directory "tests"

print_header "Documentation"

# Check documentation files
check_file "README.md"
check_file "docs/SETUP.md"
check_file "docs/DEVELOPMENT.md"
check_file "docs/TESTING.md"
check_file "docs/DEPLOYMENT.md"
check_file "docs/LANGUAGE_EXAMPLES.md"
check_file "docs/FAQ.md"

print_header "CLI Challenge"

# Check CLI challenge files
check_file "challenge-cli/server.py"
check_file "challenge-cli/Dockerfile"
check_file "challenge-cli/requirements.txt"
check_file "challenge-cli/README.md"

print_header "HTTP Challenge"

# Check HTTP challenge files
check_file "challenge-http/app.py"
check_file "challenge-http/Dockerfile"
check_file "challenge-http/requirements.txt"
check_file "challenge-http/README.md"

print_header "Test Scripts"

# Check test files
check_file "tests/test_cli.sh"
check_file "tests/test_http.sh"
check_file "tests/validate.sh"

# Check if test scripts are executable
if [ -x "tests/test_cli.sh" ]; then
    echo -e "${GREEN}✓${NC} tests/test_cli.sh (executable)"
else
    echo -e "${YELLOW}⚠${NC} tests/test_cli.sh (not executable)"
    WARNINGS=$((WARNINGS + 1))
fi

if [ -x "tests/test_http.sh" ]; then
    echo -e "${GREEN}✓${NC} tests/test_http.sh (executable)"
else
    echo -e "${YELLOW}⚠${NC} tests/test_http.sh (not executable)"
    WARNINGS=$((WARNINGS + 1))
fi

print_header "Build Configuration"

# Check build configuration files
check_file "Makefile"
check_file "docker-compose.yml"
check_file ".gitignore"
check_file "LICENSE"

print_header "System Requirements"

# Check for required/optional commands
echo "Required for deployment:"
check_command "docker"

echo ""
echo "Optional but recommended for testing:"
check_command "nc"
check_command "curl"
check_command "jq"
check_command "make"

print_header "Python Code Validation"

# Check Python syntax (optional)
if command -v python3 &> /dev/null; then
    echo -e "${YELLOW}[*] Checking Python syntax...${NC}"
    
    if python3 -m py_compile challenge-cli/server.py 2>/dev/null; then
        echo -e "${GREEN}✓${NC} challenge-cli/server.py (syntax OK)"
    else
        echo -e "${RED}✗${NC} challenge-cli/server.py (syntax error)"
        ERRORS=$((ERRORS + 1))
    fi
    
    if python3 -m py_compile challenge-http/app.py 2>/dev/null; then
        echo -e "${GREEN}✓${NC} challenge-http/app.py (syntax OK)"
    else
        echo -e "${RED}✗${NC} challenge-http/app.py (syntax error)"
        ERRORS=$((ERRORS + 1))
    fi
fi

print_header "Summary"

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed!${NC}"
    echo -e "${GREEN}Repository is ready to use.${NC}"
    exit 0
elif [ $ERRORS -eq 0 ]; then
    echo -e "${YELLOW}✓ Validation complete with $WARNINGS warning(s)${NC}"
    echo -e "${YELLOW}Repository is functional but may need attention.${NC}"
    exit 0
else
    echo -e "${RED}✗ Validation failed with $ERRORS error(s)${NC}"
    echo -e "${YELLOW}Warnings: $WARNINGS${NC}"
    exit 1
fi
