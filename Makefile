# One entry point for the whole repo. Each target delegates to the app's own
# tooling, so every app still builds and tests on its own (CI, Cloud Build).
#
#   make help            list targets
#   make run P="hello"   one prompt against the agent

AGENT := support-agent

.DEFAULT_GOAL := help
.PHONY: help install playground run test lint fmt eval check skills

help: ## List targets
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-12s %s\n", $$1, $$2}'

install: ## Install the agent's dependencies (all extras: eval, lint)
	uv sync --directory $(AGENT) --all-extras

playground: ## Chat UI for the agent on http://127.0.0.1:8000
	cd $(AGENT) && agents-cli playground

run: ## Send one prompt to the agent: make run P="your question"
	@test -n "$(P)" || { echo 'usage: make run P="your question"'; exit 1; }
	cd $(AGENT) && agents-cli run "$(P)"

test: ## Unit + integration tests (pytest)
	cd $(AGENT) && uv run pytest tests/unit tests/integration

lint: ## ruff, ty, codespell
	cd $(AGENT) && agents-cli lint

fmt: ## Auto-fix lint issues and format
	cd $(AGENT) && agents-cli lint --fix

eval: ## Run the eval suite (calls the model; costs a little)
	cd $(AGENT) && agents-cli eval run

check: lint test ## Everything that should pass before a commit

skills: ## Refresh .claude/skills from the pinned agents-cli
	./scripts/sync-agent-skills.sh
