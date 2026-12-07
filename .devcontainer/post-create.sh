#!/usr/bin/env bash
# Runs once, when the container is created.
set -euo pipefail

# Safety net: volumes created by an older image may be root-owned.
sudo chown -R "$(id -u):$(id -g)" "$HOME/.config/gcloud" "$HOME/.cache/uv"

# Project dependencies (ADK included) come from each app's lockfile, not the image.
if [[ -f support-agent/pyproject.toml ]]; then
  echo "==> support-agent: uv sync"
  uv sync --directory support-agent --all-extras
fi
if [[ -f frontend/package-lock.json ]]; then
  echo "==> frontend: npm ci"
  npm ci --prefix frontend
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
