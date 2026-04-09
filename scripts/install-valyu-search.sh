#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

VALYU_API_KEY="${1:-${VALYU_API_KEY:-}}"
if [ -z "$VALYU_API_KEY" ]; then
  echo "Usage: $0 <VALYU_API_KEY>"
  echo ""
  echo "Get a free API key at https://platform.valyu.ai/"
  exit 1
fi

echo "==> Installing valyu-search skill..."
docker compose -f "$REPO_ROOT/docker-compose.yml" --env-file "$REPO_ROOT/.env" \
  exec openclaw-gateway node dist/index.js skills install valyu-search

echo "==> Configuring valyu-search with API key..."
docker compose -f "$REPO_ROOT/docker-compose.yml" --env-file "$REPO_ROOT/.env" \
  exec openclaw-gateway node dist/index.js config set skills.entries.valyu-search.enabled true --json

docker compose -f "$REPO_ROOT/docker-compose.yml" --env-file "$REPO_ROOT/.env" \
  exec openclaw-gateway node dist/index.js config set skills.entries.valyu-search.apiKey "\"$VALYU_API_KEY\"" --json

echo "==> Restarting gateway to apply changes..."
docker compose -f "$REPO_ROOT/docker-compose.yml" --env-file "$REPO_ROOT/.env" \
  restart openclaw-gateway

echo "==> Valyu search skill is installed and configured."
echo "    Try asking: \"What risk factors did NVDA disclose in their latest 10-K?\""
