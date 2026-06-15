#!/usr/bin/env bash
# Back up all named Docker volumes used by the stack, with optional Telegram alerting.
set -euo pipefail

cd "$(dirname "$0")/.."
[ -f .env ] && set -a && . ./.env && set +a

STAMP="$(date +%Y%m%d-%H%M%S)"
OUT_DIR="${BACKUP_DIR:-./backups}"
mkdir -p "$OUT_DIR"
ARCHIVE="$OUT_DIR/private-cloud-$STAMP.tar.gz"

VOLUMES=$(docker compose config --volumes)

notify() {
  [ -n "${TELEGRAM_BOT_TOKEN:-}" ] && [ -n "${TELEGRAM_CHAT_ID:-}" ] || return 0
  curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
    -d chat_id="${TELEGRAM_CHAT_ID}" -d text="$1" >/dev/null || true
}

trap 'notify "❌ private-cloud backup FAILED at $STAMP"' ERR

tmp="$(mktemp -d)"
project="$(basename "$PWD")"
for v in $VOLUMES; do
  full="${project}_${v}"
  echo "Backing up volume: $full"
  docker run --rm -v "${full}:/data:ro" -v "$tmp:/out" alpine \
    tar czf "/out/${v}.tar.gz" -C /data .
done

tar czf "$ARCHIVE" -C "$tmp" .
rm -rf "$tmp"

echo "Backup written: $ARCHIVE"
notify "✅ private-cloud backup OK: $(basename "$ARCHIVE")"
