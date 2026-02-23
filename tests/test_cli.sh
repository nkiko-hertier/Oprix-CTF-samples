#!/bin/bash
# Test script for CLI challenge
# This script builds the CLI challenge and runs automated tests

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

TEST_FLAG="testflag{cli_challenge_v1}"
TEST_PORT=1337
CONTAINER_NAME="test_ctf_cli_$$"

echo -e "${YELLOW}[*] Starting CLI Challenge Tests${NC}"

# Build
echo -e "${YELLOW}[*] Building CLI challenge image...${NC}"
if docker build -t ctf-cli challenge-cli/; then
    echo -e "${GREEN}✓ Build successful${NC}"
else
    echo -e "${RED}✗ Build failed${NC}"
    exit 1
fi

# Run container
echo -e "${YELLOW}[*] Starting container with test flag...${NC}"
if docker run -d \
    --name "$CONTAINER_NAME" \
    -e FLAG="$TEST_FLAG" \
    -p "$TEST_PORT:$TEST_PORT" \
    ctf-cli > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Container started${NC}"
else
    echo -e "${RED}✗ Failed to start container${NC}"
    exit 1
fi

# Wait for server to be ready
sleep 2

# Test correct flag
echo -e "${YELLOW}[*] Testing correct flag submission...${NC}"
RESPONSE=$(echo "$TEST_FLAG" | nc -w2 localhost "$TEST_PORT" 2>/dev/null || echo "TIMEOUT")
if echo "$RESPONSE" | grep -q "Correct"; then
    echo -e "${GREEN}✓ Correct flag test passed${NC}"
else
    echo -e "${RED}✗ Correct flag test failed${NC}"
    echo "Response: $RESPONSE"
fi

# Test incorrect flag
echo -e "${YELLOW}[*] Testing incorrect flag submission...${NC}"
RESPONSE=$(echo "wrongflag" | nc -w2 localhost "$TEST_PORT" 2>/dev/null || echo "TIMEOUT")
if echo "$RESPONSE" | grep -q "Incorrect"; then
    echo -e "${GREEN}✓ Incorrect flag test passed${NC}"
else
    echo -e "${RED}✗ Incorrect flag test failed${NC}"
    echo "Response: $RESPONSE"
fi

# Test whitespace handling
echo -e "${YELLOW}[*] Testing whitespace handling...${NC}"
RESPONSE=$(echo "  $TEST_FLAG  " | nc -w2 localhost "$TEST_PORT" 2>/dev/null || echo "TIMEOUT")
if echo "$RESPONSE" | grep -q "Correct"; then
    echo -e "${GREEN}✓ Whitespace handling test passed${NC}"
else
    echo -e "${RED}✗ Whitespace handling test failed${NC}"
    echo "Response: $RESPONSE"
fi

# Cleanup
echo -e "${YELLOW}[*] Cleaning up...${NC}"
docker stop "$CONTAINER_NAME" > /dev/null 2>&1
docker rm "$CONTAINER_NAME" > /dev/null 2>&1
echo -e "${GREEN}✓ Cleanup complete${NC}"

echo -e "${YELLOW}[*] All CLI tests completed!${NC}"
