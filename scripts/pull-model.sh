#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

MODEL="${1:-}"
if [ -z "$MODEL" ]; then
  echo "Usage: $0 <model>"
  echo ""
  echo "Recommended models (from the guide):"
  echo "  8GB  VRAM:  qwen2.5:7b"
  echo "  16GB VRAM:  llama3.3:70b  or  qwen2.5:14b"
  echo "  24GB+ VRAM: deepseek-r1:32b"
  exit 1
fi

echo "==> Pulling model '$MODEL' into Ollama..."
docker compose -f "$REPO_ROOT/docker-compose.yml" --env-file "$REPO_ROOT/.env" \
  exec ollama ollama pull "$MODEL"

echo "==> Model '$MODEL' is ready."
