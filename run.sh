#!/usr/bin/env bash
# Runs AutoForge locally and exposes it publicly through ngrok.
set -euo pipefail
cd "$(dirname "$0")"

PORT="${PORT:-8000}"

for cmd in php ngrok; do
  command -v "$cmd" >/dev/null || { echo "error: $cmd is not installed"; exit 1; }
done

PHP_CLI_SERVER_WORKERS=4 php -S "127.0.0.1:$PORT" > /tmp/autoforge-php.log 2>&1 &
PHP_PID=$!
trap 'kill "$PHP_PID" 2>/dev/null || true' EXIT INT TERM

sleep 1
echo "Local:  http://127.0.0.1:$PORT/frontend/"
echo "Public: the URL ngrok prints below"
ngrok http "$PORT"
