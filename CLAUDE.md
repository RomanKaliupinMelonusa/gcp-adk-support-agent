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
