# Repo guide

A small monorepo: a Python ADK support agent, later a light frontend on Cloud Run.

| Path | What |
|---|---|
| `support-agent/` | ADK Python agent, scaffolded by agents-cli (its own `CLAUDE.md`, `pyproject.toml`, `uv.lock`, tests, evals) |
| `frontend/` | (planned) Next.js on Cloud Run, its own `package.json` |
| `.claude/skills/` | ADK skills, pinned to the devcontainer's `agents-cli` version; refresh with `make skills` |
| `.devcontainer/` | Shared toolchain only (pinned versions); app dependencies come from each app's lockfile |

- Run everything through the root `Makefile` (`make help`); each target delegates to the app's own tooling.
- Config: each app's `.env` is the single source of truth. Don't set `GOOGLE_*` variables in the devcontainer: python-dotenv never overrides an existing variable, so they would shadow `.env`.
- The apps talk only over HTTP / A2A / AG-UI; the frontend never imports agent code.

## Start of every session

This repo is a learning project. If [docs/learning-plan.md](docs/learning-plan.md) exists (local, gitignored), read it first: it has the goal, how we work (the learner writes the Python/ADK code, Claude explains, reviews and does the plumbing), the decisions made, and the next step. Update its *Current state* and *Next step* sections when a step is done.
