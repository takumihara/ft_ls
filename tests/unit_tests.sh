#!/bin/bash

# Unit tests for specific ft_ls behaviors

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PASSED=0
FAILED=0

FT_LS="$(cd "$(dirname "$0")/.." && pwd)/ft_ls"
TEST_DIR="/tmp/ft_ls_unit_$$"

cleanup() {
    rm -rf "$TEST_DIR"
}
trap cleanup EXIT

assert_eq() {
    local name="$1"
    local expected="$2"
    local actual="$3"

    if [ "$expected" = "$actual" ]; then
        echo -e "${GREEN}[PASS]${NC} $name"
        PASSED=$((PASSED + 1))
    else
        echo -e "${RED}[FAIL]${NC} $name"
        echo "  Expected: '$expected'"
        echo "  Actual:   '$actual'"
        FAILED=$((FAILED + 1))
    fi
}

assert_contains() {
    local name="$1"
    local pattern="$2"
    local text="$3"

    if echo "$text" | grep -qE "$pattern"; then
        echo -e "${GREEN}[PASS]${NC} $name"
        PASSED=$((PASSED + 1))
    else
        echo -e "${RED}[FAIL]${NC} $name"
        echo "  Pattern '$pattern' not found in output"
        FAILED=$((FAILED + 1))
    fi
}

assert_not_contains() {
    local name="$1"
    local pattern="$2"
    local text="$3"

    if ! echo "$text" | grep -qE "$pattern"; then
        echo -e "${GREEN}[PASS]${NC} $name"
        PASSED=$((PASSED + 1))
    else
        echo -e "${RED}[FAIL]${NC} $name"
        echo "  Pattern '$pattern' should not be in output"
        FAILED=$((FAILED + 1))
    fi
}

assert_exit_code() {
    local name="$1"
    local expected="$2"
    local actual="$3"

    if [ "$expected" -eq "$actual" ]; then
        echo -e "${GREEN}[PASS]${NC} $name (exit: $actual)"
        PASSED=$((PASSED + 1))
    else
        echo -e "${RED}[FAIL]${NC} $name"
        echo "  Expected exit code: $expected, got: $actual"
        FAILED=$((FAILED + 1))
    fi
}

assert_line_count() {
    local name="$1"
    local expected="$2"
    local text="$3"

    local actual=$(echo "$text" | wc -l | tr -d ' ')
    if [ "$expected" -eq "$actual" ]; then
        echo -e "${GREEN}[PASS]${NC} $name (lines: $actual)"
        PASSED=$((PASSED + 1))
    else
        echo -e "${RED}[FAIL]${NC} $name"
        echo "  Expected $expected lines, got $actual"
        FAILED=$((FAILED + 1))
    fi
}

# Setup
echo -e "${BLUE}Setting up test environment...${NC}\n"
mkdir -p "$TEST_DIR"
cd "$TEST_DIR"

# Create test structure
mkdir -p dir1/subdir dir2 .hidden_dir
echo "content" > file1.txt
echo "more" > file2.txt
touch .hidden
touch dir1/nested.txt
touch dir1/subdir/deep.txt
ln -s file1.txt symlink
ln -s nonexistent broken_link
touch -t 202301010000 old_file
touch -t 202312310000 new_file
chmod 755 file1.txt

echo -e "${BLUE}=== Permission String Tests ===${NC}"

output=$("$FT_LS" -l file1.txt)
assert_contains "Regular file starts with -" "^-" "$output"

output=$("$FT_LS" -l dir1)
assert_contains "Directory starts with d" "^d" "$output"

output=$("$FT_LS" -l symlink)
assert_contains "Symlink starts with l" "^l" "$output"

output=$("$FT_LS" -l file1.txt)
assert_contains "Shows rwx permissions" "r.x" "$output"

echo -e "\n${BLUE}=== Hidden File Tests ===${NC}"

output=$("$FT_LS")
assert_not_contains "Default hides dotfiles" "^\.hidden$" "$output"

output=$("$FT_LS" -a)
assert_contains "-a shows dotfiles" "\.hidden" "$output"

output=$("$FT_LS" -a)
assert_contains "-a shows ." "^\.$" "$output"

output=$("$FT_LS" -a)
assert_contains "-a shows .." "^\.\.$" "$output"

output=$("$FT_LS" -A)
assert_contains "-A shows dotfiles" "\.hidden" "$output"

output=$("$FT_LS" -A)
assert_not_contains "-A hides ." "^\.$" "$output"

echo -e "\n${BLUE}=== Sorting Tests ===${NC}"

# Default alphabetical sort
output=$("$FT_LS" -1)
first=$(echo "$output" | head -1)
# Files should be sorted alphabetically

# Reverse sort
output=$("$FT_LS" -1r)
# Should be in reverse order

# Time sort - new_file should come before old_file
output=$("$FT_LS" -1t)
new_pos=$(echo "$output" | grep -n "new_file" | cut -d: -f1)
old_pos=$(echo "$output" | grep -n "old_file" | cut -d: -f1)
if [ -n "$new_pos" ] && [ -n "$old_pos" ] && [ "$new_pos" -lt "$old_pos" ]; then
    echo -e "${GREEN}[PASS]${NC} Time sort: newer files first"
    PASSED=$((PASSED + 1))
else
    echo -e "${RED}[FAIL]${NC} Time sort: newer files should be first"
    FAILED=$((FAILED + 1))
fi

echo -e "\n${BLUE}=== Recursive Tests ===${NC}"

output=$("$FT_LS" -R)
assert_contains "-R shows dir1:" "dir1:" "$output"
assert_contains "-R shows nested content" "nested.txt" "$output"
assert_contains "-R shows subdir" "subdir:" "$output"
assert_contains "-R shows deep content" "deep.txt" "$output"

echo -e "\n${BLUE}=== Long Format Tests ===${NC}"

output=$("$FT_LS" -l)
assert_contains "-l shows total" "^total" "$output"
assert_contains "-l shows permissions" "^[-dlbcps]" "$output"
assert_contains "-l shows link count" "[0-9]+" "$output"
assert_contains "-l shows owner" "$(whoami)" "$output"

# Symlink shows target
output=$("$FT_LS" -l symlink)
assert_contains "Symlink shows target" " -> " "$output"
assert_contains "Symlink shows file1.txt" "file1.txt" "$output"

echo -e "\n${BLUE}=== Error Handling Tests ===${NC}"

"$FT_LS" nonexistent_xyz >/dev/null 2>&1
assert_exit_code "Nonexistent file returns 1" 1 $?

"$FT_LS" -z >/dev/null 2>&1
assert_exit_code "Invalid option returns 2" 2 $?

output=$("$FT_LS" -z 2>&1)
assert_contains "Invalid option shows usage" "usage:" "$output"

output=$("$FT_LS" nonexistent_xyz 2>&1)
assert_contains "Error message format" "ft_ls:" "$output"
assert_contains "Error shows filename" "nonexistent_xyz" "$output"

echo -e "\n${BLUE}=== Directory Argument Tests ===${NC}"

output=$("$FT_LS" dir1)
assert_contains "Directory lists contents" "nested.txt" "$output"

output=$("$FT_LS" -d dir1)
assert_contains "-d shows dir itself" "dir1" "$output"
assert_not_contains "-d doesn't list contents" "nested.txt" "$output"

echo -e "\n${BLUE}=== Multiple Arguments Tests ===${NC}"

output=$("$FT_LS" file1.txt file2.txt)
assert_contains "Multiple files: file1" "file1.txt" "$output"
assert_contains "Multiple files: file2" "file2.txt" "$output"

output=$("$FT_LS" dir1 dir2)
assert_contains "Multiple dirs: dir1 header" "dir1:" "$output"
assert_contains "Multiple dirs: dir2 header" "dir2:" "$output"

output=$("$FT_LS" file1.txt dir1)
assert_contains "Mixed args: file shown" "file1.txt" "$output"
assert_contains "Mixed args: dir header" "dir1:" "$output"

echo -e "\n${BLUE}=== Symlink Directory Tests ===${NC}"

ln -sf dir1 link_to_dir
output=$("$FT_LS" link_to_dir)
assert_contains "Symlink to dir lists contents" "nested.txt" "$output"

echo -e "\n${BLUE}=== Option Combination Tests ===${NC}"

output=$("$FT_LS" -la)
assert_contains "-la shows hidden" "\.hidden" "$output"
assert_contains "-la shows details" "^total" "$output"

output=$("$FT_LS" -lR dir1)
assert_contains "-lR recursive with details" "subdir:" "$output"

output=$("$FT_LS" -f)
assert_contains "-f implies -a" "\.hidden" "$output"

echo -e "\n${BLUE}=== ACL/Xattr Indicator Tests ===${NC}"

# This might show @ on macOS for files with extended attributes
output=$("$FT_LS" -l)
# Just verify it doesn't crash - actual @ depends on system

echo -e "\n${BLUE}=== Special Cases ===${NC}"

# Empty directory
mkdir empty_dir
output=$("$FT_LS" empty_dir)
if [ -z "$output" ]; then
    echo -e "${GREEN}[PASS]${NC} Empty directory returns empty output"
    PASSED=$((PASSED + 1))
else
    echo -e "${RED}[FAIL]${NC} Empty directory should return empty output"
    FAILED=$((FAILED + 1))
fi

# Broken symlink
output=$("$FT_LS" -l broken_link 2>&1)
assert_contains "Broken symlink shown" "broken_link" "$output"

# ============================================================================
# SUMMARY
# ============================================================================

echo -e "\n${BLUE}========================================${NC}"
echo -e "${BLUE}       Unit Test Summary${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "Total:  $((PASSED + FAILED))"
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"

if [ $FAILED -eq 0 ]; then
    echo -e "\n${GREEN}All unit tests passed!${NC}"
    exit 0
else
    echo -e "\n${YELLOW}Some unit tests failed.${NC}"
    exit 1
fi
