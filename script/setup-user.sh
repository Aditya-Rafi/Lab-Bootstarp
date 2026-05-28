#!/bin/bash

# ===========================================================================
# Script Name   : setup-user.sh
# Description   : Secure automation for user provisioning and SSH hardening.
# Automation Level: Production Baseline
# ===========================================================================

set -euo pipefail

DEFAULT_USERNAME="devops-admin"
USERNAME="${USERNAME:-${DEVOPS_USERNAME:-$DEFAULT_USERNAME}}"
PUBLIC_KEY_PASTE="${PUBLIC_KEY_PASTE:-${DEVOPS_PUBLIC_KEY:-}}"
PUBLIC_KEY_FILE=""
DRY_RUN=false
AUDIT_MODE=false
AUDIT_LOG="/var/log/lab-bootstrap-audit.log"

log_info()  { echo -e "[$(date +'%Y-%m-%dT%H:%M:%S%z')] \e[32m[INFO]\e[0m $*"; }
log_error() { echo -e "[$(date +'%Y-%m-%dT%H:%M:%S%z')] \e[31m[ERROR]\e[0m $*" >&2; }
log_warn()  { echo -e "[$(date +'%Y-%m-%dT%H:%M:%S%z')] \e[33m[WARN]\e[0m $*"; }

audit() {
    if [ "$AUDIT_MODE" = true ] && [ "$EUID" -eq 0 ]; then
        printf '%s %s\n' "$(date +'%Y-%m-%dT%H:%M:%S%z')" "$*" >> "$AUDIT_LOG"
    fi
}

run_cmd() {
    if [ "$DRY_RUN" = true ]; then
        log_info "[DRY RUN] $*"
    else
        "$@"
    fi
}

usage() {
    cat <<'EOD'
Usage: sudo bash script/setup-user.sh [options]

Options:
  --username NAME          Nama user target (default: devops-admin)
  --public-key KEY         Public SSH key string untuk authorized_keys
  --public-key-file PATH   Baca public key dari file
  --dry-run                Tampilkan tindakan tanpa mengeksekusi perubahan
  --audit                  Simpan catatan audit ke /var/log/lab-bootstrap-audit.log
  --help                   Tampilkan bantuan
EOD
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --username)
            USERNAME="${2:-}"
            shift 2
            ;;
        --public-key)
            PUBLIC_KEY_PASTE="${2:-}"
            shift 2
            ;;
        --public-key-file)
            PUBLIC_KEY_FILE="${2:-}"
            shift 2
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --audit)
            AUDIT_MODE=true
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

if [ "$EUID" -ne 0 ]; then
    log_error "Script ini harus dijalankan sebagai root (gunakan sudo)."
    exit 1
fi

if [ -n "$PUBLIC_KEY_FILE" ]; then
    if [ ! -f "$PUBLIC_KEY_FILE" ]; then
        log_error "Public key file tidak ditemukan: $PUBLIC_KEY_FILE"
        exit 1
    fi
    PUBLIC_KEY_PASTE="$(<"$PUBLIC_KEY_FILE")"
fi

if [ -z "$PUBLIC_KEY_PASTE" ]; then
    log_error "Public key SSH wajib disediakan melalui --public-key atau --public-key-file."
    usage
    exit 1
fi

if ! printf '%s' "$PUBLIC_KEY_PASTE" | grep -Eq '^(ssh-(rsa|ed25519)|ecdsa-sha2-nistp(256|384|521)|sk-ssh-ed25519|sk-ecdsa-sha2-nistp256) '; then
    log_error "Public key tidak valid atau format tidak dikenali."
    exit 1
fi

log_info "Memulai proses setup user baseline untuk '$USERNAME'..."
audit "start setup-user $USERNAME"

USER_HOME="$(getent passwd "$USERNAME" | cut -d: -f6 || true)"
if id "$USERNAME" &>/dev/null; then
    log_info "User '$USERNAME' sudah ada. Melewati pembuatan user."
    if [ -z "$USER_HOME" ]; then
        log_error "User '$USERNAME' ditemukan, tetapi home directory tidak tersedia."
        exit 1
    fi
else
    log_info "Membuat user baru: $USERNAME"
    run_cmd useradd -m -s /bin/bash "$USERNAME"
    run_cmd passwd -l "$USERNAME"
    USER_HOME="$(getent passwd "$USERNAME" | cut -d: -f6)"
fi

if [ -z "$USER_HOME" ]; then
    log_error "Tidak dapat menentukan home directory untuk user '$USERNAME'."
    exit 1
fi

SUDOERS_FILE="/etc/sudoers.d/$USERNAME"
log_info "Mengonfigurasi sudoers tanpa password untuk '$USERNAME'..."
run_cmd sh -c "printf '%s ALL=(ALL) NOPASSWD:ALL\n' '$USERNAME' > '$SUDOERS_FILE'"
run_cmd chmod 0440 "$SUDOERS_FILE"
audit "configured sudoers for $USERNAME"

SSH_DIR="$USER_HOME/.ssh"
AUTH_KEYS="$SSH_DIR/authorized_keys"
log_info "Menyiapkan direktori SSH untuk '$USERNAME'..."
run_cmd mkdir -p "$SSH_DIR"
run_cmd chmod 0700 "$SSH_DIR"
run_cmd sh -c "printf '%s\n' '$PUBLIC_KEY_PASTE' > '$AUTH_KEYS'"
run_cmd chmod 0600 "$AUTH_KEYS"
run_cmd chown -R "$USERNAME:$USERNAME" "$SSH_DIR"
audit "configured SSH keys for $USERNAME"

log_info "Setup user selesai dengan sukses."
if [ "$DRY_RUN" = true ]; then
    log_warn "Script dijalankan dalam mode dry-run; tidak ada perubahan yang diterapkan."
fi
