#!/usr/bin/env bash
# Sync this repo to a server over rsync/ssh and optionally rebuild the container.
# Usage: deploy/sync.sh [--build]
# Env (optional): JUNGLISH_DEPLOY_HOST  ssh host or alias (default oracle-instance, from ~/.ssh/config)
#                 JUNGLISH_DEPLOY_PATH  path relative to the remote home (default apps/junglish)
set -euo pipefail
HOST="${JUNGLISH_DEPLOY_HOST:-oracle-instance}"
DEPLOY_PATH="${JUNGLISH_DEPLOY_PATH:-apps/junglish}"   # relative to the remote home directory
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$HOST:$DEPLOY_PATH/"
rsync -az --delete \
  --exclude '.git' --exclude 'node_modules' --exclude 'app/.svelte-kit' --exclude 'app/build' \
  --exclude 'data' --exclude 'backups' --exclude 'pipeline/out' --exclude 'pipeline/seeds/raw' \
  --exclude '.venv' --exclude '.superpowers' --exclude 'docs' --exclude '.env' \
  "$ROOT/" "$DEST"
echo "synced to $DEST"
if [ "${1:-}" = "--build" ]; then
  ssh "$HOST" "cd $DEPLOY_PATH && docker compose -f deploy/docker-compose.yml up -d --build && docker compose -f deploy/docker-compose.yml ps"
fi
