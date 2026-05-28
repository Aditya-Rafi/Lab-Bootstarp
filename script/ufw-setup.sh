#!/bin/bash

# ===========================================================================
# Script Name   : ufw-setup.sh
# Description   : Configure UFW firewall baseline for SSH, HTTP, and HTTPS.
# ===========================================================================

set -euo pipefail

ALLOW_SSH_FROM="${ALLOW_SSH_FROM:-Anywhere}"
DRY_RUN=false

log_info() { echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')] [INFO] $*"; }
log_error() { echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')] [ERROR] $*" >&2; }
log_warn() { echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')] [WARN] $*"; }

run_cmd() {
    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY RUN] $*"
    else
        "$@"
    fi
}

usage() {
    cat <<INNER_EOF
Usage: sudo bash script/ufw-setup.sh [options]

Options:
  --allow-ssh-from IP   Batasi akses SSH ke alamat IP tertentu.
  --dry-run             Tampilkan tindakan tanpa mengeksekusi perubahan.
  --help                Tampilkan bantuan.
INNER_EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --allow-ssh-from)
            ALLOW_SSH_FROM="${2:-}"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --help)
            usage
            exit 0
            ;;
        *)
            log_error "Unknown argument: $1"
            usage
            exit 1
            ;;
    esac
done

if [ "$(id -u)" -ne 0 ]; then
    log_error "Script ini harus dijalankan sebagai root."
    exit 1
fi

if ! command -v ufw >/dev/null 2>&1; then
    log_error "ufw tidak ditemukan. Install dengan 'sudo apt install ufw'."
    exit 1
fi

log_info "Mengonfigurasi UFW firewall baseline..."
run_cmd ufw default deny incoming
run_cmd ufw default allow outgoing

if [ "$ALLOW_SSH_FROM" = "Anywhere" ]; then
    log_info "Mengizinkan SSH dari semua alamat (22/tcp)."
    run_cmd ufw allow 22/tcp
else
    log_info "Mengizinkan SSH hanya dari $ALLOW_SSH_FROM."
    run_cmd ufw allow from "$ALLOW_SSH_FROM" to any port 22 proto tcp
fi

log_info "Mengizinkan HTTP (80/tcp) dan HTTPS (443/tcp)."
run_cmd ufw allow 80/tcp
run_cmd ufw allow 443/tcp

run_cmd ufw --force enable
log_info "Firewall UFW berhasil diaktifkan."
run_cmd ufw status verbose
