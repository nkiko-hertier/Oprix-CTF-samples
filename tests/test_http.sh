#!/bin/bash
# Test script for HTTP challenge
# This script builds the HTTP challenge and runs automated tests

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

TEST_FLAG="testflag{http_challenge_v1}"
TEST_PORT=5000
CONTAINER_NAME="test_ctf_http_$$"

echo -e "${YELLOW}[*] Starting HTTP Challenge Tests${NC}"

# Build
echo -e "${YELLOW}[*] Building HTTP challenge image...${NC}"
if docker build -t ctf-http challenge-http/; then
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
    ctf-http > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Container started${NC}"
else
    echo -e "${RED}✗ Failed to start container${NC}"
    exit 1
fi

# Wait for server to be ready
sleep 3

# Test status endpoint
echo -e "${YELLOW}[*] Testing status endpoint...${NC}"
RESPONSE=$(curl -s http://localhost:$TEST_PORT/status)
if echo "$RESPONSE" | grep -q '"status"'; then
    echo -e "${GREEN}✓ Status endpoint test passed${NC}"
else
    echo -e "${RED}✗ Status endpoint test failed${NC}"
    echo "Response: $RESPONSE"
fi

# Test correct flag
echo -e "${YELLOW}[*] Testing correct flag submission...${NC}"
RESPONSE=$(curl -s -X POST "http://localhost:$TEST_PORT/check" \
    -H "Content-Type: application/json" \
    -d "{\"flag\":\"$TEST_FLAG\"}")
if echo "$RESPONSE" | grep -q '"correct": true'; then
    echo -e "${GREEN}✓ Correct flag test passed${NC}"
else
    echo -e "${RED}✗ Correct flag test failed${NC}"
    echo "Response: $RESPONSE"
fi

# Test incorrect flag
echo -e "${YELLOW}[*] Testing incorrect flag submission...${NC}"
RESPONSE=$(curl -s -X POST "http://localhost:$TEST_PORT/check" \
    -H "Content-Type: application/json" \
    -d '{"flag":"wrongflag"}')
if echo "$RESPONSE" | grep -q '"correct": false'; then
    echo -e "${GREEN}✓ Incorrect flag test passed${NC}"
else
    echo -e "${RED}✗ Incorrect flag test failed${NC}"
    echo "Response: $RESPONSE"
fi

# Test missing flag field
echo -e "${YELLOW}[*] Testing missing flag field...${NC}"
RESPONSE=$(curl -s -X POST "http://localhost:$TEST_PORT/check" \
    -H "Content-Type: application/json" \
    -d '{"no_flag_here":"value"}')
if echo "$RESPONSE" | grep -q "Missing"; then
    echo -e "${GREEN}✓ Missing field test passed${NC}"
else
    echo -e "${RED}✗ Missing field test failed${NC}"
    echo "Response: $RESPONSE"
fi

# Test malformed JSON
echo -e "${YELLOW}[*] Testing malformed JSON...${NC}"
RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "http://localhost:$TEST_PORT/check" \
    -H "Content-Type: application/json" \
    -d '{invalid json}')
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
if [ "$HTTP_CODE" = "400" ]; then
    echo -e "${GREEN}✓ Malformed JSON test passed${NC}"
else
    echo -e "${RED}✗ Malformed JSON test failed (HTTP $HTTP_CODE)${NC}"
fi

# Test whitespace handling
echo -e "${YELLOW}[*] Testing whitespace handling...${NC}"
RESPONSE=$(curl -s -X POST "http://localhost:$TEST_PORT/check" \
    -H "Content-Type: application/json" \
    -d "{\"flag\":\"  $TEST_FLAG  \"}")
if echo "$RESPONSE" | grep -q '"correct": true'; then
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

echo -e "${YELLOW}[*] All HTTP tests completed!${NC}"
