.DEFAULT_GOAL := help

.PHONY: help setup check update-hooks

help: ## Show available commands
	@awk 'BEGIN {FS = ":.*## "; printf "Available commands:\n"} /^[a-zA-Z_-]+:.*?## / {printf "  %-16s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

setup: ## Install the repository Git hooks and hook environments
	pre-commit install --install-hooks

check: ## Run every pre-commit check against all tracked files
	pre-commit run --all-files --show-diff-on-failure

update-hooks: ## Update hooks to their latest compatible releases
	pre-commit autoupdate
