# Test Makefile for ft_ls

.PHONY: all unit stress compare clean

all: unit

unit:
	@echo "Running unit tests..."
	@bash unit_tests.sh

stress:
	@echo "Running stress tests..."
	@bash stress_test.sh

compare:
	@echo "Running comparison tests..."
	@bash compare_with_ls.sh

full:
	@echo "Running full test suite..."
	@bash run_tests.sh

clean:
	@rm -rf /tmp/ft_ls_test_* /tmp/ft_ls_unit_* /tmp/ft_ls_stress_* /tmp/ft_ls_compare_*
