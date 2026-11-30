#!/usr/bin/env bash
set -Eeuo pipefail

cd /home/container

export PATH="/home/container/bin:$PATH"
export OLLAMA_HOST="127.0.0.1:11434"
export OLLAMA_MODELS="/home/container/data/models"
export OLLAMA_BASE_URL="http://127.0.0.1:11434"
export DATA_DIR="/home/container/data/webui"

export PORT="${SERVER_PORT:?Brak SERVER_PORT}"
export WEBUI_SECRET_KEY="${WEBUI_SECRET_KEY:?Ustaw WEBUI_SECRET_KEY}"

MODEL="${OLLAMA_MODEL:-qwen2.5:3b}"

mkdir -p bin data/models data/webui

echo "[AI HOST] Sprawdzanie Ollama..."

if [ ! -x bin/ollama ]; then
    echo "[AI HOST] Pobieranie Ollama..."

    python3 - <<'PY'
import urllib.request
urllib.request.urlretrieve(
    "https://ollama.com/download/ollama-linux-amd64.tgz",
    "/tmp/ollama.tgz"
)
PY

    mkdir -p ollama

    python3 - <<'PY'
import tarfile
with tarfile.open("/tmp/ollama.tgz", "r:gz") as archive:
    archive.extractall("ollama", filter="data")
PY

    if [ -x ollama/bin/ollama ]; then
        ln -sf /home/container/ollama/bin/ollama bin/ollama
    elif [ -x ollama/ollama ]; then
        ln -sf /home/container/ollama/ollama bin/ollama
    else
        echo "[AI HOST] Nie znaleziono pliku Ollama!"
        exit 1
    fi
fi

if [ ! -x venv/bin/open-webui ]; then
    echo "[AI HOST] Instalowanie Open WebUI..."

    python3 -m venv venv
    venv/bin/python -m pip install --upgrade pip
    venv/bin/pip install --no-cache-dir open-webui
fi

echo "[AI HOST] Uruchamianie Ollama..."

ollama serve &
OLLAMA_PID=$!
WEBUI_PID=""

cleanup() {
    echo "[AI HOST] Zatrzymywanie usług..."
    [ -n "$WEBUI_PID" ] && kill "$WEBUI_PID" 2>/dev/null || true
    kill "$OLLAMA_PID" 2>/dev/null || true
    wait 2>/dev/null || true
}

trap cleanup INT TERM

echo "[AI HOST] Oczekiwanie na Ollama..."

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
    echo "[AI HOST] Ollama nie wystartowała!"
    exit 1
fi

if ! ollama list | awk 'NR>1 {print $1}' | grep -Fxq "$MODEL"; then
    echo "[AI HOST] Pobieranie modelu $MODEL..."
    ollama pull "$MODEL"
fi

echo "[AI HOST] Uruchamianie Open WebUI..."

venv/bin/open-webui serve \
    --host 0.0.0.0 \
    --port "$PORT" &

WEBUI_PID=$!

wait "$WEBUI_PID"
