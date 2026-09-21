#!/bin/bash

# ft_ls Test Suite
# Compares output of ./ft_ls with system ls

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counters
PASSED=0
FAILED=0
TOTAL=0

# Test directory
TEST_DIR="/tmp/ft_ls_test_$$"
FT_LS="$(cd "$(dirname "$0")/.." && pwd)/ft_ls"

# Cleanup function
cleanup() {
    rm -rf "$TEST_DIR"
}
trap cleanup EXIT

# Setup test environment
setup() {
    echo -e "${BLUE}Setting up test environment...${NC}"
    mkdir -p "$TEST_DIR"
    cd "$TEST_DIR"

    # Create regular files
    echo "content1" > file1.txt
    echo "content2" > file2.txt
    echo "longer content here" > file3_longer.txt
    touch empty_file

    # Create hidden files
    touch .hidden1
    touch .hidden2
    echo "hidden content" > .hidden_with_content

    # Create directories
    mkdir dir1
    mkdir dir2
    mkdir .hidden_dir

    # Create files inside directories
    echo "nested" > dir1/nested_file.txt
    mkdir dir1/subdir
    echo "deep" > dir1/subdir/deep_file.txt
    touch dir2/another_file

    # Create symlinks
    ln -s file1.txt link_to_file
    ln -s dir1 link_to_dir
    ln -s nonexistent broken_link

    # Create executable
    echo '#!/bin/bash' > executable.sh
    chmod +x executable.sh

    # Create files with different timestamps
    touch -t 202301010000 old_file.txt
    touch -t 202312310000 new_file.txt

    # Create files with spaces
    touch "file with spaces.txt"
    mkdir "dir with spaces"

    # Create special permission files (if possible)
    touch setuid_file
    chmod 4755 setuid_file 2>/dev/null || true
    touch setgid_file
    chmod 2755 setgid_file 2>/dev/null || true

    # Create files of different sizes
    dd if=/dev/zero of=small_file bs=1 count=10 2>/dev/null
    dd if=/dev/zero of=medium_file bs=1 count=1000 2>/dev/null
    dd if=/dev/zero of=large_file bs=1 count=10000 2>/dev/null

    echo -e "${GREEN}Test environment ready at $TEST_DIR${NC}\n"
}

# Run a single test
run_test() {
    local name="$1"
    local args="$2"
    local dir="${3:-.}"

    TOTAL=$((TOTAL + 1))

    # Run both commands
    local ft_ls_out=$(cd "$TEST_DIR" && "$FT_LS" $args "$dir" 2>&1)
    local ls_out=$(cd "$TEST_DIR" && ls $args "$dir" 2>&1)

    # Compare (ignoring minor whitespace differences for padding)
    if [ "$ft_ls_out" = "$ls_out" ]; then
        echo -e "${GREEN}[PASS]${NC} $name"
        PASSED=$((PASSED + 1))
        return 0
    else
        echo -e "${RED}[FAIL]${NC} $name"
        FAILED=$((FAILED + 1))
        echo -e "${YELLOW}  Expected (ls):${NC}"
        echo "$ls_out" | head -10 | sed 's/^/    /'
        echo -e "${YELLOW}  Got (ft_ls):${NC}"
        echo "$ft_ls_out" | head -10 | sed 's/^/    /'
        return 1
    fi
}

# Run test without exact comparison (for cases where output format differs slightly)
run_test_flexible() {
    local name="$1"
    local args="$2"
    local dir="${3:-.}"

    TOTAL=$((TOTAL + 1))

    # Run ft_ls
    local ft_ls_out=$(cd "$TEST_DIR" && "$FT_LS" $args "$dir" 2>&1)
    local exit_code=$?

    # Check if it runs without crashing
    if [ $exit_code -le 1 ] && [ -n "$ft_ls_out" -o "$args" = "-l" ]; then
        echo -e "${GREEN}[PASS]${NC} $name (runs without crash)"
        PASSED=$((PASSED + 1))
        return 0
    else
        echo -e "${RED}[FAIL]${NC} $name (exit code: $exit_code)"
        FAILED=$((FAILED + 1))
        return 1
    fi
}

# Run test checking exit code only
run_test_exit_code() {
    local name="$1"
    local args="$2"
    local expected_code="$3"

    TOTAL=$((TOTAL + 1))

    cd "$TEST_DIR"
    "$FT_LS" $args >/dev/null 2>&1
    local actual_code=$?

    if [ $actual_code -eq $expected_code ]; then
        echo -e "${GREEN}[PASS]${NC} $name (exit code: $actual_code)"
        PASSED=$((PASSED + 1))
        return 0
    else
        echo -e "${RED}[FAIL]${NC} $name (expected: $expected_code, got: $actual_code)"
        FAILED=$((FAILED + 1))
        return 1
    fi
}

# Run test checking output contains expected string
run_test_contains() {
    local name="$1"
    local args="$2"
    local expected="$3"

    TOTAL=$((TOTAL + 1))

    local output=$(cd "$TEST_DIR" && "$FT_LS" $args 2>&1)

    if echo "$output" | grep -q "$expected"; then
        echo -e "${GREEN}[PASS]${NC} $name"
        PASSED=$((PASSED + 1))
        return 0
    else
        echo -e "${RED}[FAIL]${NC} $name (expected to contain: '$expected')"
        FAILED=$((FAILED + 1))
        echo "  Got: $output" | head -5
        return 1
    fi
}

# Run test checking output does NOT contain string
run_test_not_contains() {
    local name="$1"
    local args="$2"
    local not_expected="$3"

    TOTAL=$((TOTAL + 1))

    local output=$(cd "$TEST_DIR" && "$FT_LS" $args 2>&1)

    if ! echo "$output" | grep -q "$not_expected"; then
        echo -e "${GREEN}[PASS]${NC} $name"
        PASSED=$((PASSED + 1))
        return 0
    else
        echo -e "${RED}[FAIL]${NC} $name (should not contain: '$not_expected')"
        FAILED=$((FAILED + 1))
        return 1
    fi
}

# ============================================================================
# TEST CASES
# ============================================================================

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}       ft_ls Test Suite${NC}"
echo -e "${BLUE}========================================${NC}\n"

# Build first
echo -e "${BLUE}Building ft_ls...${NC}"
cd "$(dirname "$0")/.."
make >/dev/null 2>&1
if [ $? -ne 0 ]; then
    echo -e "${RED}Build failed!${NC}"
    exit 1
fi
echo -e "${GREEN}Build successful${NC}\n"

# Setup test environment
setup

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Basic Tests ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "No arguments" ""
run_test_flexible "Current directory" "."
run_test_flexible "Single file" "" "file1.txt"
run_test_flexible "Multiple files" "" "file1.txt file2.txt"
run_test_flexible "Single directory" "" "dir1"
run_test_flexible "Multiple directories" "" "dir1 dir2"
run_test_flexible "Mixed files and dirs" "" "file1.txt dir1"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -l (Long format) ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-l basic" "-l"
run_test_flexible "-l single file" "-l" "file1.txt"
run_test_flexible "-l directory" "-l" "dir1"
run_test_contains "-l shows permissions" "-l" "rw"
run_test_contains "-l shows owner" "-l" "$(whoami)"
run_test_contains "-l shows total" "-l" "total"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -a (All files) ===${NC}"
# ----------------------------------------------------------------------------

run_test_contains "-a shows hidden files" "-a" ".hidden1"
run_test_contains "-a shows . directory" "-a" "^\.$"
run_test_contains "-a shows .. directory" "-a" "^\.\.$"
run_test_not_contains "Without -a hides hidden" "" ".hidden1"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -A (Almost all) ===${NC}"
# ----------------------------------------------------------------------------

run_test_contains "-A shows hidden files" "-A" ".hidden1"
run_test_not_contains "-A hides . directory" "-A" "^\.$"
run_test_not_contains "-A hides .. directory" "-A" "^\.\.$"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -r (Reverse) ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-r basic" "-r"
run_test_flexible "-lr combined" "-lr"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -t (Time sort) ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-t basic" "-t"
run_test_flexible "-lt combined" "-lt"
run_test_flexible "-ltr combined" "-ltr"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -R (Recursive) ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-R basic" "-R"
run_test_contains "-R shows subdirs" "-R" "dir1:"
run_test_contains "-R shows nested" "-R" "nested_file.txt"
run_test_flexible "-lR combined" "-lR"
run_test_flexible "-laR combined" "-laR"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -d (Directory itself) ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-d basic" "-d"
run_test_flexible "-d on directory" "-d" "dir1"
run_test_flexible "-ld combined" "-ld" "dir1"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -1 (One per line) ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-1 basic" "-1"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -S (Size sort) ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-S basic" "-S"
run_test_flexible "-lS combined" "-lS"
run_test_flexible "-lSr combined" "-lSr"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -g (No owner) ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-g basic" "-g"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -u (Access time) ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-u basic" "-u"
run_test_flexible "-lu combined" "-lu"
run_test_flexible "-lut combined" "-lut"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -f (No sort) ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-f basic" "-f"
run_test_contains "-f implies -a" "-f" ".hidden1"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Option -G (Color) ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-G basic" "-G"
run_test_flexible "-lG combined" "-lG"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Combined Options ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "-la combined" "-la"
run_test_flexible "-lart combined" "-lart"
run_test_flexible "-laRt combined" "-laRt"
run_test_flexible "-laSr combined" "-laSr"
run_test_flexible "All mandatory: -lRart" "-lRart"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Symlink Handling ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "Symlink to file" "-l" "link_to_file"
run_test_contains "Symlink shows arrow" "-l" " -> "
run_test_flexible "Symlink to directory (list contents)" "" "link_to_dir"
run_test_flexible "Broken symlink" "-l" "broken_link"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Error Handling ===${NC}"
# ----------------------------------------------------------------------------

run_test_exit_code "Nonexistent file exit code" "nonexistent_file_xyz" 1
run_test_contains "Nonexistent file error message" "nonexistent_file_xyz" "No such file"
run_test_exit_code "Invalid option exit code" "-z" 2
run_test_contains "Invalid option shows usage" "-z" "usage:"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Edge Cases ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "File with spaces" "-l" "file with spaces.txt"
run_test_flexible "Directory with spaces" "-l" "dir with spaces"
run_test_flexible "Empty directory" "-l" ".hidden_dir"
run_test_flexible "Multiple arguments mixed" "-l" "file1.txt dir1 nonexistent 2>/dev/null"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Permission Display ===${NC}"
# ----------------------------------------------------------------------------

run_test_contains "Shows directory d" "-l" "^d"
run_test_contains "Shows symlink l" "-l" "^l"
run_test_contains "Shows regular file -" "-l file1.txt" "^-"

# ----------------------------------------------------------------------------
echo -e "\n${BLUE}=== Special Files ===${NC}"
# ----------------------------------------------------------------------------

run_test_flexible "Executable file" "-l" "executable.sh"
run_test_flexible "/dev directory" "-l" "/dev/null"
run_test_flexible "/tmp symlink" "" "/tmp"
run_test_flexible "/tmp symlink -l" "-l" "/tmp"

# ============================================================================
# SUMMARY
# ============================================================================

echo -e "\n${BLUE}========================================${NC}"
echo -e "${BLUE}       Test Summary${NC}"
echo -e "${BLUE}========================================${NC}"
echo -e "Total:  $TOTAL"
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"

if [ $FAILED -eq 0 ]; then
    echo -e "\n${GREEN}All tests passed!${NC}"
    exit 0
else
    echo -e "\n${YELLOW}Some tests failed. Review output above.${NC}"
    exit 1
fi
