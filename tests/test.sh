#!/usr/bin/env bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test counter
TESTS_PASSED=0
TESTS_FAILED=0

# Test directory
TEST_DIR=$(mktemp -d)
export CLAUDE_SWITCH_HOME="$TEST_DIR"
export Z_API_TOKEN="test_token_12345678"
SETTINGS_FILE="$TEST_DIR/.claude/settings.json"

echo -e "${YELLOW}Running claude-switch tests...${NC}"
echo "Test directory: $TEST_DIR"
echo

# Helper functions
assert_file_exists() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✓ File exists: $1${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ File does not exist: $1${NC}"
        ((TESTS_FAILED++))
    fi
}

assert_json_contains() {
    local file=$1
    local key=$2
    local expected=$3

    if grep -q "\"$key\".*\"$expected\"" "$file"; then
        echo -e "${GREEN}✓ JSON contains $key=$expected${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ JSON does not contain $key=$expected${NC}"
        cat "$file"
        ((TESTS_FAILED++))
    fi
}

assert_json_missing_key() {
    local file=$1
    local key=$2

    if ! grep -q "\"$key\"" "$file"; then
        echo -e "${GREEN}✓ JSON does not contain key: $key${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ JSON contains key: $key${NC}"
        cat "$file"
        ((TESTS_FAILED++))
    fi
}

# Test 1: Script is executable
chmod +x claude-switch
if [ -x claude-switch ]; then
    echo -e "${GREEN}✓ Script is executable${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Script is executable${NC}"
    ((TESTS_FAILED++))
fi

# Test 2: Show help (no arguments)
if ./claude-switch > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Show help without arguments${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Show help without arguments${NC}"
    ((TESTS_FAILED++))
fi

# Test 3: Add z.ai variables
if ./claude-switch -zai > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Add z.ai variables${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Add z.ai variables${NC}"
    ((TESTS_FAILED++))
fi

# Test 4: Settings file was created
assert_file_exists "$SETTINGS_FILE"

# Test 5: Verify z.ai variables in settings
assert_json_contains "$SETTINGS_FILE" "ANTHROPIC_BASE_URL" "https://api.z.ai/api/anthropic"
assert_json_contains "$SETTINGS_FILE" "API_TIMEOUT_MS" "3000000"
assert_json_contains "$SETTINGS_FILE" "ANTHROPIC_AUTH_TOKEN" "test_token_12345678"

# Test 6: Remove z.ai variables
if ./claude-switch -claude > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Remove z.ai variables${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Remove z.ai variables${NC}"
    ((TESTS_FAILED++))
fi

# Test 7: Verify variables were removed
assert_json_missing_key "$SETTINGS_FILE" "ANTHROPIC_AUTH_TOKEN"
assert_json_missing_key "$SETTINGS_FILE" "ANTHROPIC_BASE_URL"
assert_json_missing_key "$SETTINGS_FILE" "API_TIMEOUT_MS"

# Test 8: Toggle multiple times
if ./claude-switch -zai > /dev/null 2>&1 && \
   ./claude-switch -claude > /dev/null 2>&1 && \
   ./claude-switch -zai > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Toggle multiple times${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Toggle multiple times${NC}"
    ((TESTS_FAILED++))
fi

# Test 9: Verify final state is z.ai enabled
assert_json_contains "$SETTINGS_FILE" "ANTHROPIC_BASE_URL" "https://api.z.ai/api/anthropic"

# Test 10: Invalid argument returns error
if ./claude-switch -invalid > /dev/null 2>&1; then
    echo -e "${RED}✗ Invalid argument should return error${NC}"
    ((TESTS_FAILED++))
else
    echo -e "${GREEN}✓ Invalid argument returns error${NC}"
    ((TESTS_PASSED++))
fi

# Test 11: Error when Z_API_TOKEN is not set
unset Z_API_TOKEN
if ./claude-switch -zai > /dev/null 2>&1; then
    echo -e "${RED}✗ Should error when Z_API_TOKEN not set${NC}"
    ((TESTS_FAILED++))
else
    echo -e "${GREEN}✓ Errors when Z_API_TOKEN not set${NC}"
    ((TESTS_PASSED++))
fi
# Restore Z_API_TOKEN for cleanup
export Z_API_TOKEN="test_token_12345678"

# Test 12: Backup file is created
./claude-switch -zai > /dev/null 2>&1
BACKUP_FILE="$TEST_DIR/.claude/settings.json.backup"
if [ -f "$BACKUP_FILE" ]; then
    echo -e "${GREEN}✓ Backup file created${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Backup file not created${NC}"
    ((TESTS_FAILED++))
fi

# Test 13: Backup contains previous settings
# First create a settings file with specific content
echo '{"env":{"OLD_VAR":"old_value"}}' > "$SETTINGS_FILE"
./claude-switch -zai > /dev/null 2>&1
if grep -q "OLD_VAR" "$BACKUP_FILE"; then
    echo -e "${GREEN}✓ Backup contains previous settings${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ Backup does not contain previous settings${NC}"
    ((TESTS_FAILED++))
fi

# Test 14: --version flag works
if ./claude-switch --version | grep -q "claude-switch"; then
    echo -e "${GREEN}✓ --version flag works${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ --version flag failed${NC}"
    ((TESTS_FAILED++))
fi

# Test 15: -v flag works
if ./claude-switch -v | grep -q "claude-switch"; then
    echo -e "${GREEN}✓ -v flag works${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ -v flag failed${NC}"
    ((TESTS_FAILED++))
fi

# Cleanup
rm -rf "$TEST_DIR"

# Summary
echo
echo "========================================"
echo "Test Results:"
echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "${RED}Failed: $TESTS_FAILED${NC}"
echo "========================================"

if [ $TESTS_FAILED -gt 0 ]; then
    exit 1
fi

exit 0
