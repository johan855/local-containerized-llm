#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [ ! -f "$REPO_ROOT/.env" ]; then
  echo "ERROR: .env not found. Run ./scripts/setup.sh first." >&2
  exit 1
fi

echo "==> Starting OpenClaw + Ollama stack..."
docker compose -f "$REPO_ROOT/docker-compose.yml" --env-file "$REPO_ROOT/.env" up -d

echo ""
echo "==> Stack is starting. Services:"
echo "    - Ollama API:        http://localhost:${OLLAMA_HOST_PORT:-11434}"
echo "    - OpenClaw Gateway:  http://127.0.0.1:${OPENCLAW_GATEWAY_PORT:-18789}"
echo ""
echo "    Pull a model:  ./scripts/pull-model.sh qwen2.5:7b"
echo "    View logs:     docker compose logs -f"
echo "    Stop:          docker compose down"
