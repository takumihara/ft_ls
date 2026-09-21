#!/bin/bash

# Detailed comparison test between ft_ls and system ls
# This script shows side-by-side differences

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m'

FT_LS="$(cd "$(dirname "$0")/.." && pwd)/ft_ls"
TEST_DIR="/tmp/ft_ls_compare_$$"

cleanup() {
    rm -rf "$TEST_DIR"
}
trap cleanup EXIT

# Setup
mkdir -p "$TEST_DIR"
cd "$TEST_DIR"

# Create test files
echo "test" > file1
echo "test2" > file2
mkdir dir1
touch dir1/nested
touch .hidden
ln -s file1 link1
touch -t 202301010000 old
touch -t 202312310000 new

echo -e "${BLUE}=== Comparison Tests ===${NC}\n"

compare() {
    local name="$1"
    local args="$2"

    echo -e "${YELLOW}Test: $name${NC}"
    echo "Command: ls $args"
    echo ""

    local ls_out=$(ls $args 2>&1)
    local ft_ls_out=$("$FT_LS" $args 2>&1)

    echo -e "${BLUE}System ls:${NC}"
    echo "$ls_out"
    echo ""
    echo -e "${BLUE}ft_ls:${NC}"
    echo "$ft_ls_out"
    echo ""

    if [ "$ls_out" = "$ft_ls_out" ]; then
        echo -e "${GREEN}[IDENTICAL]${NC}"
    else
        echo -e "${YELLOW}[DIFFERENT]${NC}"
        echo "Diff:"
        diff <(echo "$ls_out") <(echo "$ft_ls_out") | head -20
    fi
    echo ""
    echo "----------------------------------------"
    echo ""
}

# Run comparisons
compare "Basic listing" ""
compare "Long format" "-l"
compare "All files" "-la"
compare "Reverse sort" "-lr"
compare "Time sort" "-lt"
compare "Recursive" "-R"
compare "Combined -lart" "-lart"
compare "Single file" "-l file1"
compare "Directory" "-l dir1"
compare "Symlink" "-l link1"

echo -e "${GREEN}Comparison complete${NC}"
