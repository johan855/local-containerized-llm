#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "==> Creating data directories..."
mkdir -p "$REPO_ROOT/data/openclaw-state" "$REPO_ROOT/data/workspace"

echo "==> Copying OpenClaw config..."
cp "$REPO_ROOT/config/openclaw.json" "$REPO_ROOT/data/openclaw-state/openclaw.json"

if [ ! -f "$REPO_ROOT/.env" ]; then
  echo "==> Creating .env from .env.example..."
  cp "$REPO_ROOT/.env.example" "$REPO_ROOT/.env"
  echo "    Edit .env to set OPENCLAW_GATEWAY_TOKEN and (optionally) VALYU_API_KEY."
else
  echo "==> .env already exists, skipping."
fi

echo "==> Done. Next steps:"
echo "    1. Edit .env (set a secure OPENCLAW_GATEWAY_TOKEN)"
echo "    2. docker compose up -d"
echo "    3. ./scripts/pull-model.sh qwen2.5:7b"
