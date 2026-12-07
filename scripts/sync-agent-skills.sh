#!/usr/bin/env bash
# Refresh the repo-scoped ADK skills (.claude/skills/google-agents-cli-*) from
# the skills bundled with the agents-cli baked into the devcontainer image, so
# the committed skills always match the pinned AGENTS_CLI_VERSION.
#
# Run after bumping AGENTS_CLI_VERSION and rebuilding the container, then
# commit the result. Equivalent to `agents-cli setup --workspace`, minus its
# unpinned `uv tool install` and its pull from the GitHub main branch.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

# Ask the installed agents-cli (its own interpreter) where its skills live.
cli_python="$(dirname "$(readlink -f "$(command -v agents-cli)")")/python"
bundled="$("$cli_python" -c 'from google.agents.cli.skills._bundle import get_bundled_skills_dir as d; print(d())')"
[[ -n "$bundled" ]] || { echo "agents-cli bundled skills not found" >&2; exit 1; }

echo "agents-cli $(agents-cli --version | awk '{print $NF}') -> skills from $bundled"
npx -y skills@1.5.9 add "$bundled" -y --agent "${AGENT:-claude-code}"
