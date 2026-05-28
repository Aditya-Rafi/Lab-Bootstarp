#!/bin/bash

# ===========================================================================
# Script Name   : backup-config.sh
# Description   : Automated secure compression and retention policy for critical configs.
# ===========================================================================

set -euo pipefail

BACKUP_SRC="${BACKUP_SRC:-/etc}"
BACKUP_DEST="${BACKUP_DEST:-/var/backups/system-configs}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
REMOTE_SYNC_DEST="${REMOTE_SYNC_DEST:-}"
AUDIT_LOG="${AUDIT_LOG:-/var/log/backup-config-audit.log}"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_FILE="${BACKUP_DEST}/etc_backup_${TIMESTAMP}.tar.gz"

log_info() { echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')] [INFO] $*"; }
log_error() { echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')] [ERROR] $*" >&2; }
log_warn() { echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')] [WARN] $*"; }

audit() {
    if [ "$EUID" -eq 0 ]; then
        printf '%s %s\n' "$(date +'%Y-%m-%dT%H:%M:%S%z')" "$*" >> "$AUDIT_LOG"
    fi
}

if [ "$EUID" -ne 0 ]; then
    log_error "Script ini harus dijalankan sebagai root."
    exit 1
fi

log_info "Memulai backup konfigurasi dari: $BACKUP_SRC"
audit "start backup-config from=$BACKUP_SRC dest=$BACKUP_DEST"

mkdir -p "$BACKUP_DEST"
chmod 0700 "$BACKUP_DEST"

if tar -czf "$BACKUP_FILE" --exclude="/etc/udev" "$BACKUP_SRC"; then
    chmod 0600 "$BACKUP_FILE"
    log_info "Backup berhasil dibuat: $BACKUP_FILE"
    sha256sum "$BACKUP_FILE" > "${BACKUP_FILE}.sha256"
    chmod 0600 "${BACKUP_FILE}.sha256"
    log_info "Checksum SHA256 berhasil dibuat."
    audit "created backup=$BACKUP_FILE"
else
    log_error "Gagal membuat backup konfigurasi."
    exit 1
fi

if [ -n "$REMOTE_SYNC_DEST" ]; then
    if command -v rsync >/dev/null 2>&1; then
        log_info "Menyalin backup ke remote storage: $REMOTE_SYNC_DEST"
        rsync -a --compress --delete "$BACKUP_FILE" "${BACKUP_FILE}.sha256" "$REMOTE_SYNC_DEST/"
        audit "synced backup to remote=$REMOTE_SYNC_DEST"
    else
        log_warn "REMOTE_SYNC_DEST disetel tetapi rsync tidak tersedia. Lewati remote sync."
    fi
fi

log_info "Menjalankan aturan retensi backup (${RETENTION_DAYS} hari)..."
find "$BACKUP_DEST" -type f \( -name "*.tar.gz" -o -name "*.sha256" \) -mtime +"$RETENTION_DAYS" -delete
log_info "Pembersihan retensi selesai."
audit "completed backup-config"
