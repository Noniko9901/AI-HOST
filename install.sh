#!/usr/bin/env bash
set -euo pipefail

: "${GITHUB_RAW_BASE:?Nie ustawiono GITHUB_RAW_BASE}"

GITHUB_RAW_BASE="${GITHUB_RAW_BASE%/}"

echo "=================================="
echo "       AI HOST INSTALLER"
echo "=================================="

mkdir -p /mnt/server

echo "[AI HOST] Pobieranie start.sh z GitHub..."

curl -fL --retry 3 \
  "${GITHUB_RAW_BASE}/start.sh" \
  -o /mnt/server/start.sh

chmod +x /mnt/server/start.sh

echo "[AI HOST] Instalacja zakończona!"
echo "[AI HOST] Start script gotowy."
