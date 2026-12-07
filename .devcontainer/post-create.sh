#!/usr/bin/env bash
# Runs once, when the container is created.
set -euo pipefail

# Safety net: volumes created by an older image may be root-owned.
sudo chown -R "$(id -u):$(id -g)" "$HOME/.config/gcloud" "$HOME/.cache/uv"

# Project dependencies (ADK included) come from the repo, not the image.
if [[ -f pyproject.toml ]]; then
  echo "==> uv sync"
  uv sync
fi

# Default gcloud project from the host env, if one was passed through.
if [[ -n "${GOOGLE_CLOUD_PROJECT:-}" ]]; then
  gcloud config set project "$GOOGLE_CLOUD_PROJECT" --quiet
fi

echo "==> Toolchain"
python --version
uv --version
adk --version 2>/dev/null || true
agents-cli --version 2>/dev/null || true
gcloud --version | head -n 1
terraform version | head -n 1
kubectl version --client 2>/dev/null | head -n 1
skaffold version
node --version
docker --version
