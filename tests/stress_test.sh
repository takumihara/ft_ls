#!/bin/bash

# Stress tests and edge cases for ft_ls

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PASSED=0
FAILED=0

FT_LS="$(cd "$(dirname "$0")/.." && pwd)/ft_ls"
TEST_DIR="/tmp/ft_ls_stress_$$"

cleanup() {
    rm -rf "$TEST_DIR"
}
trap cleanup EXIT

test_pass() {
    echo -e "${GREEN}[PASS]${NC} $1"
    PASSED=$((PASSED + 1))
}

test_fail() {
    echo -e "${RED}[FAIL]${NC} $1"
    FAILED=$((FAILED + 1))
}

# Setup
echo -e "${BLUE}Setting up stress test environment...${NC}\n"
mkdir -p "$TEST_DIR"
cd "$TEST_DIR"

# ============================================================================
echo -e "${BLUE}=== Large Directory Test ===${NC}"
# ============================================================================

mkdir large_dir
for i in $(seq 1 1000); do
    touch "large_dir/file_$i.txt"
done

start=$(date +%s.%N)
output=$("$FT_LS" large_dir 2>&1)
end=$(date +%s.%N)
elapsed=$(echo "$end - $start" | bc)

count=$(echo "$output" | wc -l | tr -d ' ')
if [ "$count" -eq 1000 ]; then
    test_pass "Large directory (1000 files) - listed all files in ${elapsed}s"
else
    test_fail "Large directory - expected 1000 files, got $count"
fi

# ============================================================================
echo -e "\n${BLUE}=== Deep Nesting Test ===${NC}"
# ============================================================================

mkdir -p deep/a/b/c/d/e/f/g/h/i/j
touch deep/a/b/c/d/e/f/g/h/i/j/deep_file.txt

output=$("$FT_LS" -R deep 2>&1)
if echo "$output" | grep -q "deep_file.txt"; then
    test_pass "Deep nesting (10 levels) - found nested file"
else
    test_fail "Deep nesting - couldn't find nested file"
fi

# ============================================================================
echo -e "\n${BLUE}=== Long Filename Test ===${NC}"
# ============================================================================

long_name=$(printf 'a%.0s' {1..200})
touch "$long_name"

output=$("$FT_LS" -l "$long_name" 2>&1)
if echo "$output" | grep -q "$long_name"; then
    test_pass "Long filename (200 chars)"
else
    test_fail "Long filename - not displayed correctly"
fi

# ============================================================================
echo -e "\n${BLUE}=== Special Characters in Filename ===${NC}"
# ============================================================================

touch "file with spaces"
touch "file'with'quotes"
touch 'file"with"doublequotes'
touch "file	with	tabs"
touch "file
with
newlines" 2>/dev/null || true

output=$("$FT_LS" -1 2>&1)
if echo "$output" | grep -q "file with spaces"; then
    test_pass "File with spaces"
else
    test_fail "File with spaces"
fi

if echo "$output" | grep -q "file'with'quotes"; then
    test_pass "File with single quotes"
else
    test_fail "File with single quotes"
fi

# ============================================================================
echo -e "\n${BLUE}=== Unicode Filename Test ===${NC}"
# ============================================================================

touch "日本語ファイル.txt"
touch "файл.txt"
touch "αβγδ.txt"

output=$("$FT_LS" -1 2>&1)
if echo "$output" | grep -q "日本語"; then
    test_pass "Japanese filename"
else
    test_fail "Japanese filename"
fi

# ============================================================================
echo -e "\n${BLUE}=== Many Arguments Test ===${NC}"
# ============================================================================

mkdir many_args
for i in $(seq 1 100); do
    touch "many_args/file_$i"
done

args=""
for i in $(seq 1 100); do
    args="$args many_args/file_$i"
done

output=$("$FT_LS" $args 2>&1)
count=$(echo "$output" | grep -c "file_")
if [ "$count" -eq 100 ]; then
    test_pass "Many arguments (100 files)"
else
    test_fail "Many arguments - expected 100, got $count"
fi

# ============================================================================
echo -e "\n${BLUE}=== Symlink Chain Test ===${NC}"
# ============================================================================

touch original_file
ln -s original_file link1
ln -s link1 link2
ln -s link2 link3

output=$("$FT_LS" -l link3 2>&1)
if echo "$output" | grep -q "link3 -> link2"; then
    test_pass "Symlink chain"
else
    test_fail "Symlink chain"
fi

# ============================================================================
echo -e "\n${BLUE}=== Circular Symlink Test ===${NC}"
# ============================================================================

mkdir circular_dir
ln -s ../circular_dir circular_dir/self_link 2>/dev/null || true

# Should not hang or crash
timeout 5 "$FT_LS" -R circular_dir >/dev/null 2>&1
if [ $? -eq 0 ]; then
    test_pass "Circular symlink handling (no infinite loop)"
else
    test_fail "Circular symlink handling"
fi

# ============================================================================
echo -e "\n${BLUE}=== Permission Denied Test ===${NC}"
# ============================================================================

mkdir no_read_dir
touch no_read_dir/secret
chmod 000 no_read_dir 2>/dev/null || true

output=$("$FT_LS" no_read_dir 2>&1)
exit_code=$?

chmod 755 no_read_dir 2>/dev/null || true  # Restore for cleanup

if [ $exit_code -ne 0 ] || echo "$output" | grep -qi "permission\|denied"; then
    test_pass "Permission denied handling"
else
    test_fail "Permission denied handling"
fi

# ============================================================================
echo -e "\n${BLUE}=== Empty Filename Edge Case ===${NC}"
# ============================================================================

# Test with . and ..
output=$("$FT_LS" -la . 2>&1)
if echo "$output" | grep -qE " \.$"; then
    test_pass "Current directory entry (.)"
else
    test_fail "Current directory entry"
fi

# ============================================================================
echo -e "\n${BLUE}=== Root Directory Test ===${NC}"
# ============================================================================

output=$("$FT_LS" / 2>&1)
if echo "$output" | grep -q "usr\|bin\|etc"; then
    test_pass "Root directory listing"
else
    test_fail "Root directory listing"
fi

# ============================================================================
echo -e "\n${BLUE}=== /dev Special Files Test ===${NC}"
# ============================================================================

output=$("$FT_LS" -l /dev/null 2>&1)
if echo "$output" | grep -q "^c"; then
    test_pass "/dev/null character device"
else
    test_fail "/dev/null character device"
fi

# ============================================================================
echo -e "\n${BLUE}=== Large File Size Display ===${NC}"
# ============================================================================

dd if=/dev/zero of=large_file bs=1M count=10 2>/dev/null
output=$("$FT_LS" -l large_file 2>&1)
if echo "$output" | grep -qE "[0-9]{7,}"; then
    test_pass "Large file size display"
else
    test_fail "Large file size display"
fi

# ============================================================================
echo -e "\n${BLUE}=== Memory Leak Check (if valgrind available) ===${NC}"
# ============================================================================

if command -v leaks &>/dev/null; then
    leaks_output=$(leaks --atExit -- "$FT_LS" -laR "$TEST_DIR" 2>&1)
    if echo "$leaks_output" | grep -q "0 leaks"; then
        test_pass "No memory leaks detected"
    else
        echo "$leaks_output" | grep -A2 "leaks for"
        test_fail "Memory leaks detected"
    fi
else
    echo -e "${YELLOW}[SKIP]${NC} Memory leak check (leaks not available)"
fi

# ============================================================================
echo -e "\n${BLUE}=== Performance Test ===${NC}"
# ============================================================================

# Create a large nested structure
mkdir -p perf_test
for i in $(seq 1 10); do
    mkdir -p "perf_test/dir_$i"
    for j in $(seq 1 100); do
        touch "perf_test/dir_$i/file_$j"
    done
done

start=$(date +%s.%N)
"$FT_LS" -lR perf_test >/dev/null 2>&1
end=$(date +%s.%N)
elapsed=$(echo "$end - $start" | bc)

if (( $(echo "$elapsed < 5" | bc -l) )); then
    test_pass "Performance test (1000 files in ${elapsed}s)"
else
    test_fail "Performance test - too slow (${elapsed}s)"
fi

# ============================================================================
# SUMMARY
# ============================================================================

echo -e "\n${BLUE}========================================${NC}"
echo -e "${BLUE}       Stress Test Summary${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "Total:  $((PASSED + FAILED))"
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"

if [ $FAILED -eq 0 ]; then
    echo -e "\n${GREEN}All stress tests passed!${NC}"
    exit 0
else
    echo -e "\n${YELLOW}Some stress tests failed.${NC}"
    exit 1
fi
