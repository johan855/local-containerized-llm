#!/usr/bin/env python3
"""Manage the OpenClaw + Ollama Docker stack."""

import argparse
import json
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
CONFIG = ROOT / "config" / "openclaw.json"
ENV_FILE = ROOT / ".env"
ENV_EXAMPLE = ROOT / ".env.example"
STATE_DIR = ROOT / "data" / "state"

RECOMMENDED_MODELS = {
    "8gb":  "qwen2.5:7b",
    "16gb": "llama3.3:70b",
    "24gb": "deepseek-r1:32b",
}


def compose(*args):
    return subprocess.run(
        ["docker", "compose", "--env-file", str(ENV_FILE), *args],
        cwd=str(ROOT),
    )


def cmd_setup(_args):
    """Create .env from template and copy config into the state directory."""
    if not ENV_FILE.exists():
        shutil.copy(ENV_EXAMPLE, ENV_FILE)
        print("Created .env from .env.example — set OPENCLAW_GATEWAY_TOKEN before starting.")
    else:
        print(".env already exists.")

    STATE_DIR.mkdir(parents=True, exist_ok=True)
    dest = STATE_DIR / "openclaw.json"
    if not dest.exists():
        shutil.copy(CONFIG, dest)
        print(f"Copied config to {dest}")
    else:
        print(f"Config already exists at {dest}")

    (ROOT / "data" / "workspace").mkdir(parents=True, exist_ok=True)
    print("\nReady. Edit .env, then run: python manage.py up")


def cmd_up(_args):
    compose("up", "-d")


def cmd_down(_args):
    compose("down")


def cmd_status(_args):
    compose("ps")


def cmd_logs(args):
    svc = [args.service] if args.service else []
    compose("logs", "-f", "--tail", "50", *svc)


def cmd_pull_model(args):
    print(f"Pulling '{args.model}' into Ollama...")
    compose("exec", "ollama", "ollama", "pull", args.model)


def cmd_set_model(args):
    """Update openclaw.json to use a different model."""
    model_id = args.model

    for path in [CONFIG, STATE_DIR / "openclaw.json"]:
        if not path.exists():
            continue
        with open(path) as f:
            cfg = json.load(f)

        cfg["models"]["providers"]["ollama"]["models"] = [
            {
                "id": model_id,
                "name": args.name or model_id,
                "reasoning": args.reasoning,
                "input": ["text"],
                "cost": {"input": 0, "output": 0, "cacheRead": 0, "cacheWrite": 0},
                "contextWindow": args.context,
                "maxTokens": args.max_tokens,
            }
        ]
        cfg["agents"]["defaults"]["model"]["primary"] = f"ollama/{model_id}"

        with open(path, "w") as f:
            json.dump(cfg, f, indent=2)
            f.write("\n")

    print(f"Model set to {model_id}. Restart the stack to apply: python manage.py down && python manage.py up")


def main():
    parser = argparse.ArgumentParser(description="Manage OpenClaw + Ollama stack")
    sub = parser.add_subparsers(dest="command", required=True)

    sub.add_parser("setup", help="Create .env and seed data directories")
    sub.add_parser("up", help="Start the stack")
    sub.add_parser("down", help="Stop the stack")
    sub.add_parser("status", help="Show running services")

    p = sub.add_parser("pull-model", help="Pull a model into Ollama")
    p.add_argument("model", help=f"Model tag (recommended: {', '.join(RECOMMENDED_MODELS.values())})")

    p = sub.add_parser("set-model", help="Set the active model in config")
    p.add_argument("model", help="Model tag, e.g. qwen2.5:7b")
    p.add_argument("--name", help="Display name (defaults to model tag)")
    p.add_argument("--context", type=int, default=131072, help="Context window size")
    p.add_argument("--max-tokens", type=int, default=8192, help="Max output tokens")
    p.add_argument("--reasoning", action="store_true", help="Flag model as reasoning-capable")

    p = sub.add_parser("logs", help="Tail service logs")
    p.add_argument("service", nargs="?", help="Service name (default: all)")

    args = parser.parse_args()
    {
        "setup": cmd_setup,
        "up": cmd_up,
        "down": cmd_down,
        "pull-model": cmd_pull_model,
        "set-model": cmd_set_model,
        "status": cmd_status,
        "logs": cmd_logs,
    }[args.command](args)


if __name__ == "__main__":
    main()
