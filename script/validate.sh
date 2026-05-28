#!/bin/bash

# ===========================================================================
# Script Name   : validate.sh
# Description   : Validate system hardening state, SSH, firewall, and backup.
# ===========================================================================

set -euo pipefail

FAIL=0

log_info() { echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')] [INFO] $*"; }
log_error() { echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')] [ERROR] $*" >&2; FAIL=1; }
log_warn() { echo "[$(date +'%Y-%m-%dT%H:%M:%S%z')] [WARN] $*"; }

if [ "$(id -u)" -ne 0 ]; then
    log_error "Script ini harus dijalankan sebagai root."
    exit 1
fi

log_info "Menjalankan validasi sistem..."

if command -v sshd >/dev/null 2>&1; then
    if sshd -t >/dev/null 2>&1; then
        log_info "Konfigurasi SSH valid."
    else
        log_error "Konfigurasi SSH tidak valid. Periksa /etc/ssh/sshd_config."
    fi
else
    log_warn "sshd tidak ditemukan di sistem."
fi

if command -v ufw >/dev/null 2>&1; then
    if ufw status | grep -q "Status: active"; then
        log_info "UFW aktif."
        ufw status verbose | sed 's/^/    /'
    else
        log_error "UFW tidak aktif atau belum dikonfigurasi."
    fi
else
    log_warn "ufw tidak ditemukan."
fi

if id devops-admin >/dev/null 2>&1; then
    SSH_DIR="/home/devops-admin/.ssh"
    if [ -d "$SSH_DIR" ]; then
        log_info "Mengecek izin direktori $SSH_DIR"
        stat -c '%n %a' "$SSH_DIR"
    else
        log_error "Direktori $SSH_DIR tidak ditemukan."
    fi
    AUTH_KEYS="$SSH_DIR/authorized_keys"
    if [ -f "$AUTH_KEYS" ]; then
        log_info "Mengecek izin $AUTH_KEYS"
        stat -c '%n %a' "$AUTH_KEYS"
    else
        log_error "File $AUTH_KEYS tidak ditemukan."
    fi
else
    log_warn "User devops-admin tidak ditemukan. Periksa setup-user.sh."
fi

if [ -d /var/backups/system-configs ]; then
    LATEST_BACKUP=$(find /var/backups/system-configs -maxdepth 1 -type f -name '*.tar.gz' | sort | tail -n 1 || true)
    if [ -n "$LATEST_BACKUP" ]; then
        log_info "Backup terbaru: $LATEST_BACKUP"
    else
        log_warn "Tidak ada backup .tar.gz yang ditemukan di /var/backups/system-configs."
    fi
else
    log_warn "Direktori backup tidak ditemukan: /var/backups/system-configs"
fi

if command -v systemctl >/dev/null 2>&1; then
    if systemctl is-active ssh >/dev/null 2>&1; then
        log_info "Service SSH aktif."
    else
        log_warn "Service SSH tidak aktif."
    fi
fi

log_info "Pemeriksaan sysctl dasar..."
sysctl net.ipv4.ip_forward net.ipv4.conf.all.rp_filter net.ipv4.conf.default.rp_filter 2>/dev/null || true

if [ "$FAIL" -ne 0 ]; then
    log_error "Validasi sistem selesai dengan kesalahan."
    exit 1
fi

log_info "Validasi sistem selesai tanpa kesalahan penting."
