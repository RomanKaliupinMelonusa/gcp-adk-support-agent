# Learning plan and progress

Status as of 2026-12-07. Update the **Current state** and **Next step** sections at the end of each session.

## Goal

Learn **Python** and **Google ADK** by building a realistic support agent, one feature at a time. Shipping a product is not the goal.

- **Learner:** a senior engineer with TypeScript, Node.js and general cloud experience. Skip programming basics. Explain Python and ADK by mapping them to their TypeScript/Node equivalents.
- **Domain:** an enterprise support and refund assistant for support staff, test customers and field technicians.
- **Target architecture:** what the agent should eventually look like, used as a map rather than as the scope.
  - ADK 2.x on Agent Runtime (classifier graph, approval step, grounding)
  - Agent Search over manuals and KB articles
  - MCP servers on Cloud Run (Firestore, ServiceNow)
  - Firestore (RMA drafts, cases, registered equipment)
  - A2A to a parts-pricing agent
  - Sessions and Memory Bank
  - A light frontend on Cloud Run
  - Terraform
  - GitHub Actions with Workload Identity Federation
  - one dev project, `prj-d-support-adk`

## How we work

- **The learner writes the Python and ADK code.** Claude explains the concept, gives a short exercise spec, points to the ADK docs and skills, then reviews the code for idiomatic Python and ADK, not only whether it runs.
- **Claude writes the plumbing** that isn't the learning goal: devcontainer, Makefile, Terraform, CI YAML.
- **Build approach:** a walking skeleton. First a thin core that runs end to end, from local code through tests and evals to a deployed agent. Then add features as vertical slices: code, tests, evals and deploy for each, on its own branch with its own pull request.
- **Features go into ADK's extension points:** tools, callbacks and plugins (similar to Express middleware), sub-agents and graph workflows, services (session, memory), and A2A.
- **Out of scope for learning:** IAP, Next.js/CopilotKit polish, voice, and real ServiceNow or Salesforce sandboxes. Fake tools teach the same things.

## Decisions made

| Decision | Choice | Why |
|---|---|---|
| Repo layout | Monorepo with `support-agent/` (Python) and a planned `frontend/` (TypeScript) | Two languages with separate deploys; `agents-cli` expects to run from its project folder |
| Dev environment | One shared devcontainer with tools only and pinned versions; dependencies come from each app's lockfile | One developer, and the two toolchains don't conflict |
| ADK skills | Kept in `.claude/skills/` at repo level, matching the pinned `agents-cli` 1.17.0; refreshed with `make skills` | Versioned with the repo; `agents-cli setup` would pull unpinned skills from GitHub `main` |
| Scaffold | `agents-cli` `adk_python`, prototype mode, no deployment target yet | Smallest standard core; Terraform is added at the deploy step |
| Config | Each app's `.env` is the only source of config; the devcontainer sets no `GOOGLE_*` variables | `python-dotenv` doesn't override existing variables, so container values hid `.env` |
| Deploy target (planned) | Agent Runtime for the agent; Cloud Run for the frontend | Managed, nothing billed while idle, sessions built in |
| Frontend Terraform (planned) | In `support-agent/deployment/terraform/` | One state file and one apply for a single dev project |

## Current state

Commit `26844b1`: "Add support-agent skeleton and repo plumbing".

- `support-agent/` is the unmodified template agent. It has the sample `get_weather` and `get_current_time` tools, model `gemini-3.8-flash`, and `GOOGLE_CLOUD_LOCATION=global` in `.env`.
- `make test` passes (5 of 5), `make lint` is clean, and `make run P="..."` answers through Vertex AI.
- There is no deployment target, no Terraform and no CI yet.
- Root `Makefile` targets: `help install playground run test lint fmt eval check skills`.

**Pending:** rebuild the devcontainer to pick up the environment and path fixes, then check that `make install && make test` pass in the fresh container.

## Roadmap

### Phase 1: the core

- [x] Devcontainer, repo-level ADK skills, monorepo layout
- [x] Scaffold `support-agent/`, add a Makefile, fix the config bug
- [ ] **Code walkthrough:** read through `app/agent.py`, `fast_api_app.py`, `app_utils/` and `tests/` with Claude, covering what each part does, what the learner owns and what belongs to the template
- [ ] **Python tooling:** a quick tour of uv, ruff, ty and pytest, compared with npm, eslint, tsc and vitest
- [ ] `app/models.py`: pydantic domain types (`Equipment`, `Case`, `RefundRequest`)
- [ ] `app/repositories.py`: a `Protocol` interface with an in-memory fake (Firestore replaces it later)
- [ ] `app/tools.py`: replace the weather and time samples with `lookup_equipment` and `get_case`, which return errors as results the model can explain
- [ ] Unit tests for the tools, and one eval set with a pass threshold
- [ ] Deploy: `scaffold enhance --deployment-target agent_runtime`, a Cloud Storage bucket for Terraform state, `terraform apply`, `agents-cli deploy`

### Phase 2: features as vertical slices

- [ ] Session state and guardrail callbacks (refund amount limit, warranty check)
- [ ] Classifier routing to sub-agents (refund, troubleshooting, warranty) as a graph workflow
- [ ] Human approval for refunds above a threshold (RequestInput)
- [ ] Agent Search grounding over a few PDF manuals
- [ ] Swap the in-memory fake for Firestore through MCP Toolbox, which tests the repository design
- [ ] A2A: write the parts-pricing agent and call it
- [ ] Memory Bank
- [ ] CI with GitHub Actions and Workload Identity Federation (move the generated workflows to the root `.github/` and add path filters)
- [ ] Frontend on Cloud Run (AG-UI), last and optional

## Python ↔ TypeScript cheat sheet

| TypeScript / Node | Python |
|---|---|
| npm / pnpm, `package.json`, lockfile | `uv`, `pyproject.toml`, `uv.lock` |
| `node_modules` | `.venv` (also holds its own `python` binary) |
| `tsc` strict | type hints + `ty` (in the template) or pyright |
| zod | pydantic |
| jest / vitest | pytest + fixtures |
| eslint + prettier | ruff |
| async/await | `asyncio`; ADK streams with `async for event in ...` |
| interfaces | `typing.Protocol` |

## Next step

After the rebuild: **the code walkthrough of the generated `support-agent/` code.**

To resume in a new Claude Code session, say: *"Read docs/learning-plan.md and let's continue with the next step."*
