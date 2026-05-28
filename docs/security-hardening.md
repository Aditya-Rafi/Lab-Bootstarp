# OS-Level Hardening Specifications

Dokumen ini merangkum standar hardening sesuai **CIS Linux Benchmarks Level 1** dan praktik terbaik keamanan operasi.

## Standar Hardening
- **CIS Linux Benchmarks Level 1** sebagai acuan minimal.
- **SSH hardening** dengan key-based authentication, dihapuskan password login dan root login.
- **Firewall minimal surface** menggunakan `ufw`.
- **System hardening** menggunakan `sysctl` untuk mematikan forwarding dan penegakan reverse path filtering.

## SSH Hardening
Gunakan `configs/sshd_config.template` sebagai referensi konfigurasi aman.

Contoh pengaturan penting:
- `PermitRootLogin no`
- `PasswordAuthentication no`
- `ChallengeResponseAuthentication no`
- `PubkeyAuthentication yes`
- `PermitEmptyPasswords no`
- `X11Forwarding no`
- `ClientAliveInterval 300`
- `ClientAliveCountMax 2`
- `LogLevel VERBOSE`

## Firewall Hardening
Prinsip dasar firewall:
- `ufw default deny incoming`
- `ufw default allow outgoing`
- `ufw allow 22/tcp`
- `ufw allow 80/tcp`
- `ufw allow 443/tcp`

`script/ufw-setup.sh` membuat aturan firewall yang idempotent dan konsisten.

## System Hardening (`sysctl`)
Parameter yang harus diverifikasi:
```bash
sudo sysctl net.ipv4.ip_forward
sudo sysctl net.ipv4.conf.all.rp_filter
sudo sysctl net.ipv4.conf.default.rp_filter
sudo sysctl net.ipv6.conf.all.disable_ipv6
```
Idealnya:
- `net.ipv4.ip_forward = 0`
- `net.ipv4.conf.all.rp_filter = 1`
- `net.ipv4.conf.default.rp_filter = 1`
- `net.ipv6.conf.all.disable_ipv6 = 0` atau sesuai kebijakan jaringan

## Verifikasi Keamanan
Lakukan pemeriksaan berikut:
```bash
sudo sshd -t
sudo ufw status verbose
sudo sysctl -a | grep -E 'ip_forward|rp_filter|disable_ipv6'
```

## Prinsip Operasional
- Backup konfigurasi dijalankan secara berkala.
- Semua skrip konfigurasi harus dilengkapi audit log dan idempotensi.
- Public key pengguna disimpan di `configs/` hanya sebagai template, jangan commit private key.
