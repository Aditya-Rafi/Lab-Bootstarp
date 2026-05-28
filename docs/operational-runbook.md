# Operational Runbook

Dokumen ini menyediakan panduan operasional untuk deploy, verifikasi, dan pemulihan host baseline Linux.

## Tujuan
- Menjaga host production-ready dengan baseline hardening.
- Menyediakan langkah yang konsisten untuk provisioning, audit, dan recovery.
- Mendokumentasikan pengecekan harian dan tindakan cepat saat insiden.

## Ruang Lingkup
- Target: Linux Ubuntu/Debian server.
- Komponen: akses SSH, firewall `ufw`, backup konfigurasi, validasi post-deploy.
- Skrip terkait: `script/setup-user.sh`, `script/ufw-setup.sh`, `script/backup-config.sh`, `script/validate.sh`.

## Persiapan Sebelum Deploy
1. Pastikan server terhubung ke jaringan dan dapat diakses via konsol atau SSH.
2. Siapkan public SSH key untuk akun admin.
3. Pastikan server menjalankan Ubuntu/Debian 20.04 atau lebih baru.
4. Update sistem dan install dependency:
   ```bash
   sudo apt update && sudo apt upgrade -y
   sudo apt install -y openssh-server ufw rsync
   ```

## Langkah Deploy
1. Siapkan akun admin:
   ```bash
   sudo bash script/setup-user.sh --username devops-admin --public-key "ssh-ed25519 AAAA..."
   ```
2. Terapkan firewall baseline:
   ```bash
   sudo bash script/ufw-setup.sh
   ```
3. Jalankan backup konfigurasi awal:
   ```bash
   sudo bash script/backup-config.sh
   ```
4. Jalankan validasi akhir:
   ```bash
   sudo bash script/validate.sh
   ```

## Checklist Validasi Post-Deploy
- `sudo sshd -t`
- `sudo ufw status verbose`
- `sudo ss -tulpn | grep -E '22|80|443'`
- `sudo ls -ld /home/devops-admin/.ssh`
- `sudo ls -l /home/devops-admin/.ssh/authorized_keys`
- `sudo find /var/backups/system-configs -maxdepth 1 -type f -mtime -1`

## Monitoring dan Pemeriksaan Harian
- Periksa status firewall:
  ```bash
  sudo ufw status verbose
  ```
- Periksa log SSH jika ada kegagalan login:
  ```bash
  sudo journalctl -u ssh -n 50 --no-pager
  ```
- Verifikasi backup terbaru:
  ```bash
  sudo ls -1 /var/backups/system-configs | tail -n 5
  ```

## Backup dan Retention
- Default retention: 7 hari.
- Lokasi backup: `/var/backups/system-configs`.
- Backup harus memiliki pasangan file `.tar.gz` dan `.sha256`.
- Untuk remote storage, set environment variable `REMOTE_SYNC_DEST` pada `backup-config.sh`.

## Tindakan Insiden Cepat
- Jika SSH tidak tersedia, gunakan konsol fisik atau remote management.
- Jika firewall memblokir akses, jalankan:
  ```bash
  sudo ufw disable
  ```
- Jika perlu rollback konfigurasi, gunakan backup terbaru:
  ```bash
  sudo tar -xzf /var/backups/system-configs/etc_backup_YYYYMMDD_HHMMSS.tar.gz -C /
   ```

## Catatan Operasional
- Hindari perubahan langsung pada `/etc/ssh/sshd_config` tanpa pengujian.
- Gunakan `configs/sshd_config.template` sebagai referensi untuk konfigurasi yang dapat di-review.
- Selalu uji `sshd -t` setelah perubahan konfigurasi.
- Jangan commit private key ke repository.
