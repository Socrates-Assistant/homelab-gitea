#!/usr/bin/env bash
# Back up Gitea: database dump + data folder (repos, attachments, conf/app.ini with the secret key).
# Run from anywhere:  ./scripts/backup.sh
# Phase 2 adds restic (encryption, off-site copy) and a nightly launchd job on top of this.
set -euo pipefail

cd "$(dirname "$0")/.."
set -a; source .env; set +a

BACKUP_DIR="${BACKUP_DIR:?set BACKUP_DIR in .env}"
KEEP_DAYS="${KEEP_DAYS:-14}"
STAMP="$(date +%Y-%m-%d_%H%M)"
DEST="$BACKUP_DIR/$STAMP"

if [ ! -d "$(dirname "$BACKUP_DIR")" ]; then
  echo "Backup drive not found: $(dirname "$BACKUP_DIR"). Is the SSD plugged in?" >&2
  exit 1
fi
mkdir -p "$DEST"

echo "1/4 Dumping database"
docker compose exec -T db pg_dump -U gitea -d gitea --format=custom > "$DEST/gitea-db.dump"

echo "2/4 Stopping Gitea so the data folder is consistent"
docker compose stop server
trap 'docker compose start server >/dev/null' EXIT

echo "3/4 Archiving data folder"
tar -czf "$DEST/gitea-data.tar.gz" gitea

echo "4/4 Starting Gitea"
docker compose start server
trap - EXIT

# Fail loudly if anything came out empty
for f in "$DEST/gitea-db.dump" "$DEST/gitea-data.tar.gz"; do
  [ -s "$f" ] || { echo "Backup file is empty: $f" >&2; exit 1; }
done
tar -tzf "$DEST/gitea-data.tar.gz" | grep -q 'gitea/gitea/conf/app.ini' \
  || { echo "app.ini missing from archive" >&2; exit 1; }

# Prune old backups
find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d -mtime +"$KEEP_DAYS" -exec rm -rf {} +

echo "Backup done: $DEST ($(du -sh "$DEST" | cut -f1))"
