#!/bin/bash
# Unified cloud backup — run as: backup.sh <keepass|keepass-pin|wow>
# Driven by backup@<target>.timer (daily 16:00); keepass-pin is manual only.

set -euo pipefail

# Drive layout (gdrive:Backups/KeePass):
#   Current/          mirror of ~/KeePass (daily)
#   Archive/YYYYMMDD/ files the daily run replaced or deleted, pruned after a year
#   Pinned/           manual snapshots (keepass-pin), never rotated or pruned
KEEPASS_SRC="$HOME/KeePass"
KEEPASS_DB="$KEEPASS_SRC/Database.kdbx"
KEEPASS_DEST="gdrive:Backups/KeePass"

check_kdbx() {
    [ -f "$KEEPASS_DB" ] || { echo "Error: $KEEPASS_DB not found"; exit 1; }
    # KDBX signature; refuse to upload anything else (truncated/garbage file)
    [ "$(head -c4 "$KEEPASS_DB" | od -An -tx1 | tr -d ' \n')" = "03d9a29a" ] \
        || { echo "Error: $KEEPASS_DB has no KDBX header"; exit 1; }
}

backup_keepass() {
    check_kdbx
    rclone sync "$KEEPASS_SRC" "$KEEPASS_DEST/Current" --exclude ".stfolder/**" \
        --backup-dir "$KEEPASS_DEST/Archive/$(date +%Y%m%d)"
    rclone delete "$KEEPASS_DEST/Archive" --min-age 365d
    rclone rmdirs "$KEEPASS_DEST/Archive" --leave-root
}

backup_keepass-pin() {
    check_kdbx
    rclone copyto "$KEEPASS_DB" "$KEEPASS_DEST/Pinned/Database-$(date +%Y%m%d).kdbx"
}

backup_wow() {
    local src="$HOME/Games/World of Warcraft/_retail_/WTF"
    local backup_dir="$HOME/Backups/WoW/WTF"
    local staging="$backup_dir/latest"
    local dest="gdrive:Games/WoW/WTF Backups"

    mkdir -p "$staging"
    rsync -a --delete "$src/" "$staging/"

    tar -czf "$backup_dir/backup-$(date +%Y%m%d%H%M%S).tar.gz" -C "$staging" .

    # Keep only the last 10 archives locally; Drive mirrors the rotation.
    ls -t "$backup_dir"/backup-*.tar.gz | tail -n +11 | xargs -r rm
    rclone sync "$backup_dir" "$dest" --include "*.tar.gz" --delete-excluded
}

TARGET="${1:-}"
case "$TARGET" in
    keepass|keepass-pin|wow)
        echo "Starting $TARGET backup..."
        "backup_$TARGET"
        echo "$TARGET backup completed at $(date)"
        ;;
    *)
        echo "usage: $(basename "$0") <keepass|keepass-pin|wow>" >&2
        exit 1
        ;;
esac
