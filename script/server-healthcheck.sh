#!/bin/bash

# ==============================================================================
# Script Name   : server-healthcheck.sh
# Description   : Production system telemetry and resource threshold analysis.
# ==============================================================================

set -u

# Thresholds (Batas Toleransi Kritis)
DISK_THRESHOLD=85
RAM_THRESHOLD=90
CPU_THRESHOLD=80

log_status() {
    local status=$1
    local message=$2
    if [ "$status" = "OK" ]; then
        echo -e "[\e[32mOK\e[0m] $message"
    else
        echo -e "[\e[31mCRITICAL\e[0m] $message"
    fi
}

echo "=== SYSTEM PERFORMANCE AUDIT [$(date)] ==="

# 1. Analisis CPU Load
CPU_LOAD=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')
CPU_INT=${CPU_LOAD%.*}
if [ "$CPU_INT" -gt "$CPU_THRESHOLD" ]; then
    log_status "CRITICAL" "Penggunaan CPU sangat tinggi: ${CPU_LOAD}% (Batas: ${CPU_THRESHOLD}%)"
else
    log_status "OK" "Penggunaan CPU stabil: ${CPU_LOAD}%"
fi

# 2. Analisis RAM
RAM_USAGE_PCT=$(free | grep Mem | awk '{print $3/$2 * 100.0}')
RAM_INT=${RAM_USAGE_PCT%.*}
if [ "$RAM_INT" -gt "$RAM_THRESHOLD" ]; then
    log_status "CRITICAL" "Penggunaan RAM kritis: ${RAM_INT}%"
else
    log_status "OK" "Penggunaan RAM aman: ${RAM_INT}%"
fi

# 3. Analisis Disk Space (Root Partition)
DISK_USAGE_PCT=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
if [ "$DISK_USAGE_PCT" -gt "$DISK_THRESHOLD" ]; then
    log_status "CRITICAL" "Penyimpanan penuh: ${DISK_USAGE_PCT}% digunakan."
else
    log_status "OK" "Ruang penyimpanan aman: ${DISK_USAGE_PCT}% digunakan."
fi

# 4. Deteksi Systemd Services yang Gagal (Failed Units)
FAILED_SERVICES=$(systemctl list-units --state=failed --no-legend | wc -l)
if [ "$FAILED_SERVICES" -gt 0 ]; then
    log_status "CRITICAL" "Ditemukan $FAILED_SERVICES service yang mati/error! Jalankan 'systemctl list-units --state=failed'"
else
    log_status "OK" "Semua systemd services berjalan normal."
fi
