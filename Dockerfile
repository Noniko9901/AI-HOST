FROM ollama/ollama:latest

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1

USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-venv \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/open-webui-venv && \
    /opt/open-webui-venv/bin/pip install --upgrade pip && \
    /opt/open-webui-venv/bin/pip install open-webui

WORKDIR /home/container

COPY start.sh /opt/ai-host/start.sh

RUN chmod +x /opt/ai-host/start.sh && \
    mkdir -p /home/container/data/models \
    /home/container/data/webui

ENV OLLAMA_HOST=127.0.0.1:11434
ENV OLLAMA_MODELS=/home/container/data/models
ENV OLLAMA_BASE_URL=http://127.0.0.1:11434
ENV DATA_DIR=/home/container/data/webui

EXPOSE 8080

# Pterodactyl controls the startup command.
ENTRYPOINT []

CMD ["bash", "/opt/ai-host/start.sh"]
