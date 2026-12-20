#################################################################################
# GLOBALS                                                                       #
#################################################################################

PACKAGE_NAME = module_name
PYTHON_INTERPRETER = python

#################################################################################
# COMMANDS                                                                      #
#################################################################################


## Install Python dependencies
.PHONY: requirements
requirements:
	uv sync

## Delete all temporary files and directories (keeps .venv)
.PHONY: clean
clean:
	@echo "Cleaning up temporary files and directories..."
	find . \( -path ./.venv -o -path ./.git \) -prune -o -type d \( \
		-name "__pycache__" \
		-o -name "*.egg-info" \
		-o -name ".ipynb_checkpoints" \
		-o -name ".pytest_cache" \
		-o -name ".ruff_cache" \
		-o -name ".mypy_cache" \
		-o -name ".hypothesis" \
		-o -name ".tox" \
		-o -name ".nox" \
		\) -prune -exec rm -rf {} +
	find . \( -path ./.venv -o -path ./.git \) -prune -o -type f \( \
		-name "*.py[co]" \
		-o -name ".coverage" \
		-o -name ".coverage.*" \
		-o -name "coverage.xml" \
		-o -name ".DS_Store" \
		\) -exec rm -f {} +
	rm -rf htmlcov build dist .eggs site .benchmarks

## Delete everything from clean, plus the virtual environment
.PHONY: clean-all
clean-all: clean
	rm -rf .venv
	@echo "Removed .venv. Run 'make requirements' to recreate it."

## Lint using ruff (verify code quality; use `make format` to do formatting)
.PHONY: lint
lint:
	uv run ruff format --check
	uv run ruff check

## Format source code with ruff (fixes issues and formats code)
.PHONY: format
format:
	uv run ruff check --fix
	uv run ruff format

## Type check with pyright
.PHONY: typecheck
typecheck:
	uv run pyright

## Run tests
.PHONY: test
test:
	uv run pytest -v --durations=5 --cov=$(PACKAGE_NAME) --cov-report=term-missing

## Precommit checks (lint, typecheck, test)
.PHONY: check
check: lint typecheck test


#################################################################################
# PROJECT RULES                                                                 #
#################################################################################


## Make dataset
.PHONY: data
data: requirements
	uv run python src/$(PACKAGE_NAME)/dataset.py 


#################################################################################
# Self Documenting Commands                                                     #
#################################################################################

.DEFAULT_GOAL := help

define PRINT_HELP_PYSCRIPT
import re, sys; \
lines = '\n'.join([line for line in sys.stdin]); \
matches = re.findall(r'\n## (.*)\n[\s\S]+?\n([a-zA-Z_-]+):', lines); \
print('Available rules:\n'); \
print('\n'.join(['{:25}{}'.format(*reversed(match)) for match in matches]))
endef
export PRINT_HELP_PYSCRIPT

help:
	@$(PYTHON_INTERPRETER) -c "${PRINT_HELP_PYSCRIPT}" < $(MAKEFILE_LIST)
