# OpenClaw + Ollama (Docker)

Run [OpenClaw](https://docs.openclaw.ai/) with any local model via [Ollama](https://ollama.com/) — entirely in Docker.

Based on: [How to Run OpenClaw with Any Model Locally Using Ollama](https://medium.com/@unicodeveloper/how-to-run-openclaw-with-any-model-locally-using-ollama-step-by-step-guide-35682c16073d)

## Prerequisites

- Docker & Docker Compose
- Sufficient VRAM for your chosen model (see model recommendations below)

## Quick Start

```bash
# 1. Set up directories and config
./scripts/setup.sh

# 2. Edit .env — set a secure OPENCLAW_GATEWAY_TOKEN
nano .env

# 3. Start the stack
./scripts/start.sh

# 4. Pull a model into Ollama
./scripts/pull-model.sh qwen2.5:7b
```

The OpenClaw gateway will be available at `http://127.0.0.1:18789`.

## Recommended Models

| VRAM   | Model             | Command                                  |
|--------|-------------------|------------------------------------------|
| 8 GB   | Qwen 2.5 7B      | `./scripts/pull-model.sh qwen2.5:7b`    |
| 16 GB  | Llama 3.3 70B     | `./scripts/pull-model.sh llama3.3:70b`   |
| 16 GB  | Qwen 2.5 14B     | `./scripts/pull-model.sh qwen2.5:14b`   |
| 24 GB+ | DeepSeek R1 32B   | `./scripts/pull-model.sh deepseek-r1:32b`|

OpenClaw recommends at least 64k context length for agent workflows.

## Search & Deep Research (Valyu)

Add web search, academic search, and deep research capabilities:

```bash
# Get a free API key at https://platform.valyu.ai/
./scripts/install-valyu-search.sh YOUR_VALYU_API_KEY
```

This installs the `valyu-search` skill from ClawHub, which provides:
- **Search API** — 36+ sources (web, academic, financial, biomedical)
- **Contents API** — extract clean markdown from any URL
- **Answer API** — synthesized responses with citations
- **DeepResearch API** — multi-step research reports

## Architecture

```
┌──────────────┐     ┌───────────────────┐     ┌────────────┐
│ Browser/CLI  │────▸│  nginx proxy      │────▸│  OpenClaw  │
│              │     │  :18789 (host)    │     │  Gateway   │
└──────────────┘     └───────────────────┘     └─────┬──────┘
                                                     │
                                               ┌─────▼──────┐
                                               │   Ollama    │
                                               │  (models)   │
                                               └─────────────┘
```

- **openclaw_internal** — isolated network between OpenClaw and Ollama
- **openclaw_edge** — bridge network for outbound internet (model pulls, Valyu, etc.)

## File Structure

```
.
├── docker-compose.yml              # Main compose file
├── .env.example                    # Environment template
├── config/
│   └── openclaw.json               # OpenClaw config (copied to data/ on setup)
├── docker/
│   └── openclaw-proxy/
│       └── nginx.conf              # Reverse proxy for local UI access
├── scripts/
│   ├── setup.sh                    # First-run setup
│   ├── start.sh                    # Start the stack
│   ├── pull-model.sh               # Pull a model into Ollama
│   └── install-valyu-search.sh     # Install Valyu search skill
└── data/                           # Persistent data (gitignored)
    ├── openclaw-state/             # Gateway state + config
    └── workspace/                  # Agent workspace
```

## Common Commands

```bash
# Start
docker compose up -d

# Stop
docker compose down

# View logs
docker compose logs -f

# View logs for a specific service
docker compose logs -f openclaw-gateway

# Restart gateway (e.g. after config changes)
docker compose restart openclaw-gateway

# List models in Ollama
docker compose exec ollama ollama list

# Pull a new model
./scripts/pull-model.sh <model-name>
```
