.DEFAULT_GOAL := help

# Requires the Rust toolchain from rust-toolchain.toml and the prettier CLI
# (3.x) on PATH; printWidth and proseWrap come from .prettierrc.

.PHONY: help
help: ## Show available targets
	@awk 'BEGIN { FS = "## " } /^[a-zA-Z0-9_-]+:.* ##/ \
	{ sub(/:.*/, "", $$1); printf "  %-16s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

.PHONY: lint
lint: ## Run cargo fmt and clippy
	cargo fmt --check
	cargo clippy --all-targets --locked -- -D warnings

.PHONY: test
test: ## Run the test suite
	cargo test --locked

.PHONY: build
build: ## Build the release binary
	cargo build --release --locked

.PHONY: format
format: ## Rewrite every Markdown file with Prettier
	prettier --write "**/*.md"

.PHONY: format-check
format-check: ## Verify Markdown formatting without changing files
	prettier --check "**/*.md"

# scripts/spec-check.mjs states every rule it enforces; it needs only Node
# built-ins.
.PHONY: spec-check
spec-check: ## Verify the specification format
	node scripts/spec-check.mjs

.PHONY: check
check: lint format-check spec-check test build ## Run every gate: lint, format-check, spec-check, test, build
