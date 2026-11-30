#!/usr/bin/env bash
set -Eeuo pipefail

export OLLAMA_HOST="127.0.0.1:11434"
export OLLAMA_MODELS="/home/container/data/models"
export OLLAMA_BASE_URL="http://127.0.0.1:11434"
export DATA_DIR="/home/container/data/webui"
export PORT="${SERVER_PORT:?Missing SERVER_PORT}"
export WEBUI_SECRET_KEY="${WEBUI_SECRET_KEY:?Missing secret key}"

MODEL="${OLLAMA_MODEL:-qwen2.5:3b}"

mkdir -p "$OLLAMA_MODELS" "$DATA_DIR"

echo "[AI HOST] Checking Ollama..."

command -v ollama >/dev/null || {
    echo "[ERROR] Ollama is missing from Docker image!"
    exit 1
}

echo "[AI HOST] Starting Ollama..."

ollama serve &
OLLAMA_PID=$!
WEBUI_PID=""

cleanup() {
    kill "$WEBUI_PID" "$OLLAMA_PID" 2>/dev/null || true
    wait 2>/dev/null || true
}

trap cleanup EXIT INT TERM

echo "[AI HOST] Waiting for API..."

READY=0

for i in $(seq 1 90); do
    if python3 -c '
import urllib.request
urllib.request.urlopen(
    "http://127.0.0.1:11434/api/tags",
    timeout=2
).read()
' 2>/dev/null; then
        READY=1
        break
    fi

    sleep 2
done

if [ "$READY" -ne 1 ]; then
    echo "[ERROR] Ollama did not start!"
    exit 1
fi

if ! ollama list | awk 'NR>1 {print $1}' | grep -Fxq "$MODEL"; then
    echo "[AI HOST] Downloading model $MODEL..."
    ollama pull "$MODEL"
fi

echo "[AI HOST] Starting Open WebUI..."

/opt/open-webui-venv/bin/open-webui serve \
    --host 0.0.0.0 \
    --port "$PORT" &

WEBUI_PID=$!

wait "$WEBUI_PID"
