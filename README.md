# OpenClaw Config

Production-ready configuration for my OpenClaw assistant running on a Raspberry Pi with Telegram integration, OpenRouter as provider, and read-only Docker visibility for live local checks.

## Current architecture

- **Host**: Raspberry Pi / DietPi
- **Runtime**: Docker Compose
- **Container**: `openclaw_assistant`
- **Image**: `ghcr.io/openclaw/openclaw:latest`
- **Network mode**: `host`
- **Primary model**: `openrouter/free`
- **Gateway mode**: `local`
- **Telegram**: enabled
- **Docker socket access**: read-only
- **Security posture**:
  - Secrets stored only in `.env`
  - `.env` is not tracked by Git
  - Docker socket mounted read-only
  - Web/browser tool groups denied
  - Agent sandbox mode set to `off` only to allow internal local tooling needed for Docker inspection

## Repository layout

This repository is the clean source of truth for configuration and helper scripts.

Live runtime remains separate on the host, so production data and secrets are not mixed with versioned files.

Tracked files include:

- `docker-compose.yml`
- `README.md`
- `env.example`
- `morpheus`
- `generar_reporte.sh`

Not tracked:

- `.env`
- `data/`
- runtime state
- chat history
- local backups

## Environment variables

Create a local `.env` file next to `docker-compose.yml`.

Required variables:

- `TELEGRAM_BOT_TOKEN`
- `OPENROUTER_API_KEY`
- `ALLOWED_TELEGRAM_USERS`

## Deployment notes

The compose stack currently uses:

- host networking for stable Telegram connectivity
- user mapping `1000:990`
- persistent bind mount for assistant state
- read-only Docker socket mount
- Docker binary mount
- ARM library mount for live Docker command support

## Helper scripts

### `morpheus`

Small wrapper to send a local prompt to the OpenClaw agent inside the container.

Example:

    ./morpheus "Run a read-only live check and tell me only the names and status of running containers. Return only Verified and Assumed."

### `generar_reporte.sh`

Generates a quick local health report into:

`data/status_report.txt`

This helper is environment-specific and may reference containers that do not exist in every deployment.

## Validation commands

Check running identity and Docker visibility:

    docker exec -u node openclaw_assistant sh -lc 'id && docker ps --no-trunc'

Check configured model status:

    docker exec -u node openclaw_assistant sh -lc 'export HOME=/home/node; openclaw models status'

Check fallback models:

    docker exec -u node openclaw_assistant sh -lc 'export HOME=/home/node; openclaw models fallbacks list'

Check recent logs:

    docker logs --tail 50 openclaw_assistant

## Operational notes

Current observed-good state:

- Morpheus works through `./morpheus`
- Telegram is operational
- Docker read-only inspection works from inside the container
- Runtime is pinned to `openrouter/free`
- Fallbacks are currently `0`

## Security reminder

Never commit:

- `.env`
- API keys
- tokens
- generated runtime data
- exported logs containing secrets
