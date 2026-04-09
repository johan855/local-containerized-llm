# Local Containerized LLM — OpenClaw + Ollama

Run [OpenClaw](https://github.com/openclaw/openclaw) with any local model via [Ollama](https://ollama.com/), fully containerized with Docker Compose.

No cloud API keys required. Your model runs on your hardware — fast, private, and free.

## Architecture

| Service | Image | Role |
|---------|-------|------|
| `ollama` | `ollama/ollama` | Serves local LLMs |
| `openclaw` | `ghcr.io/openclaw/openclaw` | Agent gateway |
| `proxy` | `nginx:alpine` | Reverse proxy — handles WebSocket upgrade and local loopback for auto-pairing |

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (with Compose v2)
- Python 3.11+ (for the management script)
- GPU recommended (8 GB+ VRAM)

## Quick Start

```bash
# 1. Initial setup — creates .env and seeds data directories
python manage.py setup

# 2. Edit .env — set OPENCLAW_GATEWAY_TOKEN to a random secret
#    (e.g. openssl rand -hex 32)

# 3. Start the stack
python manage.py up

# 4. Pull a model into Ollama (pick one for your VRAM)
python manage.py pull-model qwen2.5:7b       # 8 GB VRAM
python manage.py pull-model llama3.3:70b      # 16 GB VRAM
python manage.py pull-model deepseek-r1:32b   # 24 GB+ VRAM

# 5. Open the UI
#    http://127.0.0.1:18789
```

## Switching Models

```bash
# Pull the new model
python manage.py pull-model deepseek-r1:32b

# Update the config
python manage.py set-model deepseek-r1:32b --reasoning

# Restart
python manage.py down && python manage.py up
```

## Adding Valyu Search & Deep Research

[Valyu](https://valyu.ai/) provides web, academic, financial, and biomedical search as an OpenClaw skill.

1. Get an API key at [platform.valyu.ai](https://platform.valyu.ai/) (free credits on signup).
2. Install the skill inside the running container:

```bash
docker compose exec openclaw openclaw skills install valyu-search
```

3. Configure it:

```bash
docker compose exec openclaw openclaw config set skills.entries.valyu-search.enabled true --json
docker compose exec openclaw openclaw config set skills.entries.valyu-search.apiKey '"YOUR_VALYU_API_KEY"' --json
```

4. Restart the gateway:

```bash
docker compose exec openclaw openclaw gateway --force
```

## Management Commands

| Command | Description |
|---------|-------------|
| `python manage.py setup` | Create `.env` and seed data directories |
| `python manage.py up` | Start the stack |
| `python manage.py down` | Stop the stack |
| `python manage.py status` | Show running services |
| `python manage.py pull-model <tag>` | Pull a model into Ollama |
| `python manage.py set-model <tag>` | Set the active model in config |
| `python manage.py logs [service]` | Tail logs (all services or one) |

With Pipenv installed, you can also use `pipenv run setup`, `pipenv run up`, etc.

## Recommended Models

| VRAM | Model | Notes |
|------|-------|-------|
| 8 GB | `qwen2.5:7b` | Good general-purpose, 128k context |
| 16 GB | `llama3.3:70b` | Strong reasoning and instruction following |
| 24 GB+ | `deepseek-r1:32b` | Reasoning model with chain-of-thought |

OpenClaw recommends at least 64k context length for agent workflows.

## GPU Support

For NVIDIA GPUs on Docker Desktop (Windows/WSL2), ensure the [Docker Desktop is using the WSL2 backend and that your NVIDIA drivers support WSL2 GPU acceleration](https://docs.docker.com/desktop/features/gpu/) is installed. Ollama will automatically detect and use available GPUs.

## File Structure

```
.
├── docker-compose.yml    # Stack definition
├── .env.example          # Environment template
├── config/
│   └── openclaw.json     # OpenClaw gateway + model config
├── proxy/
│   └── nginx.conf        # Reverse proxy config
├── manage.py             # Management CLI
├── Pipfile               # Python environment
└── data/                 # Runtime data (gitignored)
    ├── state/            # OpenClaw state + config
    └── workspace/        # Agent workspace
```
