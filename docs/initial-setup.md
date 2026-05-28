# Initial Server Provisioning Guide

Dokumen ini menjelaskan standardisasi penyediaan (*provisioning*) awal sistem operasi Linux Ubuntu/Debian Server sebelum diintegrasikan ke ekosistem otomatisasi.

## Tujuan
- Menetapkan baseline host yang aman.
- Menyiapkan user operasional dan akses SSH kunci.
- Menerapkan firewall `ufw` dan konfigurasi backup.
- Menyediakan langkah validasi yang dapat direproduksi.

## Prasyarat
- Ubuntu/Debian 20.04 atau lebih baru.
- Akses root atau `sudo`.
- Public SSH key untuk user admin.

## 1. Update Sistem dan Install Dependency
```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y openssh-server ufw rsync
```

## 2. Konfigurasi SSH Awal
1. Jalankan `script/setup-user.sh` untuk membuat user dan mengunci akses password:
   ```bash
   sudo bash script/setup-user.sh --username devops-admin --public-key "ssh-ed25519 AAAA..."
   ```
2. Gunakan template konfigurasi `configs/sshd_config.template` jika ingin menerapkan aturan SSH hardening secara manual.
3. Verifikasi konfigurasi SSH:
   ```bash
   sudo sshd -t
   ```

## 3. Konfigurasi Firewall Baseline
1. Terapkan aturan firewall `ufw` untuk batasan port minimal:
   ```bash
   sudo bash script/ufw-setup.sh
   ```
2. Periksa status firewall:
   ```bash
   sudo ufw status verbose
   ```
3. Pastikan port 22, 80, dan 443 terbuka sesuai kebutuhan, lalu semua port lain ditolak.

## 4. Inisialisasi Backup Konfigurasi
1. Jalankan backup konfigurasi untuk membuat titik awal:
   ```bash
   sudo bash script/backup-config.sh
   ```
2. Pastikan file backup dan checksum dibuat di `/var/backups/system-configs`.

## 5. Verifikasi Bootstrapping
Pastikan semua langkah berhasil dengan menjalankan:
```bash
sudo bash script/validate.sh
```

## Checklist Verifikasi
- `sudo sshd -t`
- `sudo ufw status verbose`
- `sudo ss -tulpn | grep -E '22|80|443'`
- `sudo ls -ld /home/devops-admin/.ssh`
- `sudo cat /home/devops-admin/.ssh/authorized_keys`
- `sudo find /var/backups/system-configs -maxdepth 1 -type f -mtime -1`

## Catatan Operasional
- Ganti `devops-admin` dengan nama user yang sesuai jika organisasi Anda menggunakan naming convention berbeda.
- Pastikan `PUBLIC_KEY` tidak pernah disimpan sebagai plaintext di repository.
- Untuk production readiness, gunakan `ALLOW_SSH_FROM` untuk membatasi akses SSH ke alamat IP spesifik.
