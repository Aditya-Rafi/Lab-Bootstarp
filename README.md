[![Linux Standard](https://img.shields.io/badge/OS-Ubuntu%20%2F%20Debian-orange?style=flat-square&logo=ubuntu)](https://ubuntu.com)
[![Security Aligned](https://img.shields.io/badge/Security-CIS%20Compliant-success?style=flat-square)](https://www.cisecurity.org/)

Repositori ini merepresentasikan **foundation DevOps** untuk penerapan konfigurasi baseline Linux yang aman dan otomatisasi operasional. Target host adalah Linux Ubuntu/Debian dengan hardening pada akses SSH, firewall, backup konfigurasi, dan validasi operasional.

## 🎯 Tujuan Proyek
- Menetapkan baseline host yang aman untuk target Ubuntu/Debian.
- Menyediakan provisioning user yang idempotent dan SSH key-only access.
- Menerapkan firewall minimal surface dengan `ufw`.
- Mengotomasi backup konfigurasi, verifikasi checksum, dan retensi otomatis.

## 🧩 Peran Komponen
- `script/setup-user.sh` → provisioning user, hardening SSH, konfigurasi sudo tanpa password.
- `script/ufw-setup.sh` → konfigurasi `ufw` idempotent untuk port 22, 80, 443.
- `script/backup-config.sh` → backup konfigurasi, checksum SHA256, pembersihan retensi.
- `script/validate.sh` → validasi post-deploy untuk SSH, firewall, izin file, dan backup.
- `docs/` → panduan operational runbook, jaringan, dan hardening.
- `configs/` → template konfigurasi yang dapat dikelola dan diadaptasi.

## 🖥️ Target Host
Host target adalah Linux Ubuntu/Debian dengan prinsip keamanan berikut:
- SSH key-only access
- password authentication dimatikan
- root login dinonaktifkan
- firewall `ufw` diterapkan sebagai batas permukaan serangan
- konfigurasi backup dan validasi otomatis tersedia

## 📦 Dependencies
- `bash`
- `sudo`
- `openssh-server`
- `ufw`
- `rsync`
- `coreutils`
- `tar`
- `sha256sum`
- `systemctl`

## 🚀 Deployment Cepat
1. Update sistem dan install dependency:
   \`\`\`bash
   sudo apt update && sudo apt upgrade -y
   sudo apt install -y openssh-server ufw rsync
   \`\`\`
2. Siapkan user admin dan SSH key:
   \`\`\`bash
   sudo bash script/setup-user.sh --username devops-admin --public-key "ssh-ed25519 AAAA..."
   \`\`\`
3. Terapkan firewall baseline:
   \`\`\`bash
   sudo bash script/ufw-setup.sh
   \`\`\`
4. Inisialisasi backup konfigurasi:
   \`\`\`bash
   sudo bash script/backup-config.sh
   \`\`\`
5. Jalankan validasi akhir:
   \`\`\`bash
   sudo bash script/validate.sh
   \`\`\`

## ✅ Perintah Validasi
- `sudo sshd -t`
- `sudo ufw status verbose`
- `sudo ss -tulpn | grep -E '22|80|443'`
- `sudo journalctl -u ssh -n 50 --no-pager`
- `sudo ls -ld /home/devops-admin/.ssh`
- `sudo ls -l /home/devops-admin/.ssh/authorized_keys`

## 📁 Struktur Repository
- `README.md`
- `docs/initial-setup.md`
- `docs/network-basic.md`
- `docs/security-hardening.md`
- `docs/operational-runbook.md`
- `script/` → automatisasi deploy, firewall, backup, validasi
- `configs/` → template konfigurasi SSH dan firewall
- `.github/workflows/` → pipeline lint Bash

## 🛠️ Git & CI/CD Minimal
Gunakan Git sebagai sumber kebenaran.
- Commit perubahan skrip dan dokumentasi setelah pengujian.
- Jalankan `shellcheck script/*.sh` sebelum push.
- Pipeline GitHub Actions memeriksa sintaks Bash di folder `script/`.

## 🔒 Prinsip Keamanan Operasional
- Jangan simpan private key di repository.
- Gunakan key pair terpisah untuk akses produksi.
- Untuk tim, gunakan secret manager atau vault untuk provisioning SSH key.

## 📈 What’s Next
- Integrasi Ansible atau Terraform untuk provisioning otomatis.
- Tambahkan `systemd` timer untuk backup dan validasi periodik.
- Perkuat observabilitas dengan logging terpusat dan audit trail.
