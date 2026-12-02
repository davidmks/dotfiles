SHELL_SCRIPTS := $(shell find . -name '*.sh' -not -path './.git/*' -not -path './claude/skills/synced/*') $(wildcard bin/*) githooks/pre-commit
PYTHON_DIR := claude/hooks

.PHONY: lint format test secrets

lint:
	shellcheck $(SHELL_SCRIPTS)
	shfmt --diff $(SHELL_SCRIPTS)
	uvx ruff@latest check $(PYTHON_DIR)
	uvx ruff@latest format --check $(PYTHON_DIR)

format:
	shfmt --write $(SHELL_SCRIPTS)
	uvx ruff@latest check --fix $(PYTHON_DIR)
	uvx ruff@latest format $(PYTHON_DIR)

test:
	/usr/bin/python3 -B -m unittest discover -s $(PYTHON_DIR) -p '*_test.py'

# Scans every commit in history, not only staged changes like the pre-commit hook.
secrets:
	gitleaks git --redact --no-banner .
