# Start stack, print tokenized dashboard URL and WebSocket URL from inside the gateway container.
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

$compose = Join-Path $Root "docker-compose.clawbot-local.yml"
$envFile = Join-Path $Root ".env"
if (-not (Test-Path $envFile)) {
  Write-Error "Missing .env — copy .env.example to .env and set OPENCLAW_GATEWAY_TOKEN."
}

docker compose -f $compose --env-file $envFile up -d

Write-Host "`n--- Dashboard (HTTP, token in URL fragment) ---" -ForegroundColor Cyan
docker compose -f $compose --env-file $envFile exec -T openclaw-gateway node openclaw.mjs dashboard --no-open

Write-Host "`n--- Gateway WebSocket (use from host browser / clients via localhost proxy) ---" -ForegroundColor Cyan
Write-Host "WS URL: ws://127.0.0.1:18789"
Write-Host "(From another machine, replace 127.0.0.1 with this host's LAN IP and ensure the port is reachable.)"

Write-Host "`n--- Probe (JSON excerpt: explicit target URL) ---" -ForegroundColor Cyan
docker compose -f $compose --env-file $envFile exec -T openclaw-gateway node openclaw.mjs gateway probe --json --url ws://127.0.0.1:18789 2>&1 | Select-String -Pattern '"url":|"localLoopbackUrl"' | ForEach-Object { $_.Line }
