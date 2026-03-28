# List Telegram pairing requests (run from repo root after you messaged the bot).
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root
docker compose -f (Join-Path $Root "docker-compose.clawbot-local.yml") --env-file (Join-Path $Root ".env") exec -T openclaw-gateway node openclaw.mjs pairing list telegram
