
# 🤖 AI HOST
### Ollama + Open WebUI for Pterodactyl

Self-hosted AI server running inside one Pterodactyl container.

## Features

- Ollama AI engine
- Open WebUI interface
- Automatic model installation
- GitHub Raw installer
- Single Pterodactyl server
- Persistent model storage

## Default AI model

`qwen2.5:3b`

## Installation

1. Import `egg-ai-host-github.json` into Pterodactyl.
2. Create a server using AI HOST Egg.
3. Assign one network allocation.
4. Configure the GitHub Raw URL.
5. Set a secure WebUI secret key.
6. Start the server.

## GitHub repository structure

```text
AI-HOST/
├── egg-ai-host-github.json
├── install.sh
├── start.sh
└── README.md
```

## GitHub Raw URL

Replace YOUR_USERNAME with your GitHub username:

`https://raw.githubusercontent.com/YOUR_USERNAME/AI-HOST/main`

## Ports

| Service | Port |
|---|---|
| Open WebUI | Pterodactyl allocated port |
| Ollama | 11434 (internal only) |

## Security

- Keep Ollama bound to localhost.
- Use a unique WebUI secret key.
- Use HTTPS through a reverse proxy.
- Never expose Ollama API publicly without authentication.

## Requirements

- Linux x86_64
- Python 3
- Python venv and pip
- Internet connection
- Sufficient RAM and disk space

## License

MIT
