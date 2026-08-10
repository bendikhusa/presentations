#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

echo "[$(date -Is)] Pulling latest..."
git pull --ff-only

echo "[$(date -Is)] Installing dependencies..."
npm ci

echo "[$(date -Is)] Building presentations..."
bash scripts/build.sh

echo "[$(date -Is)] Syncing to webroot..."
rsync -a --delete dist/ /var/www/bnei.dk/html/presentations/

echo "[$(date -Is)] Deploy complete."
