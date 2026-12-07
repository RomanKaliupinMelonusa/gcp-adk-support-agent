# ADK + GCP development image.
# Multi-arch (amd64 / arm64), so it runs natively on Apple Silicon.
ARG PYTHON_VERSION=3.12
FROM mcr.microsoft.com/devcontainers/python:1-${PYTHON_VERSION}-bookworm

# Optional pin for the global `adk` CLI (empty = latest). The project's own
# ADK version is pinned in its pyproject.toml / uv.lock, not here.
ARG ADK_VERSION=""

# Pin for the global `agents-cli` (Google Agents CLI). Pinned so every rebuild
# and every teammate gets the same version; bump deliberately.
ARG AGENTS_CLI_VERSION="1.17.0"

# uv / uvx: Python + dependency management (also runs `uvx agent-starter-pack`).
# Pinned; bump deliberately (and keep CI's setup-uv on the same version).
COPY --from=ghcr.io/astral-sh/uv:0.13.13 /uv /uvx /usr/local/bin/

# Google Cloud CLI from Google's apt repo, plus the components Cloud Code and
# GKE / Cloud Run deployments rely on.
# (The base image's Yarn apt repo has an expired key and breaks apt-get update; drop it.)
RUN rm -f /etc/apt/sources.list.d/yarn.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends apt-transport-https ca-certificates gnupg curl jq \
 && curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg \
      | gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg \
 && echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" \
      > /etc/apt/sources.list.d/google-cloud-sdk.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends \
      google-cloud-cli \
      google-cloud-cli-gke-gcloud-auth-plugin \
      google-cloud-cli-skaffold \
      kubectl \
 && apt-get clean && rm -rf /var/lib/apt/lists/*

# Global `adk` CLI, so `adk create` / `adk web` work before a project venv exists.
# Inside a project, the venv's `adk` (pinned version) comes first on PATH.
RUN UV_TOOL_DIR=/opt/uv-tools UV_TOOL_BIN_DIR=/usr/local/bin \
    uv tool install "google-adk${ADK_VERSION:+==${ADK_VERSION}}"

# Global `agents-cli` (scaffold / eval / deploy / publish ADK agents).
# Only the CLI lives in the image; its agent skills are installed per project
# (scripts/sync-agent-skills.sh) and committed to the repo.
RUN UV_TOOL_DIR=/opt/uv-tools UV_TOOL_BIN_DIR=/usr/local/bin \
    uv tool install "google-agents-cli==${AGENTS_CLI_VERSION}"

# Mount points for the named volumes. Creating them here owned by `vscode`
# means a fresh volume inherits that ownership instead of coming up as root.
RUN mkdir -p /home/vscode/.config/gcloud /home/vscode/.cache/uv \
 && chown -R vscode:vscode /home/vscode/.config /home/vscode/.cache

# The uv cache is on a volume (a different filesystem), so hardlinks fail: copy instead.
ENV UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1
