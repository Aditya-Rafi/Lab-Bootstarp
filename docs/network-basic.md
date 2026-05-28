# Network Infrastructure & Observability Baseline

Dokumen ini mendefinisikan baseline jaringan untuk host target dan menyediakan perintah observabilitas yang penting untuk operasi DevOps.

## Pemetaan Port Terbuka
| Port | Protokol | Layanan | Deskripsi |
| --- | --- | --- | --- |
| 22 | TCP | OpenSSH | Akses manajemen jarak jauh aman lewat SSH key-only |
| 80 | TCP | HTTP | HTTP hanya digunakan untuk redirect ke HTTPS jika diperlukan |
| 443 | TCP | HTTPS | Trafik aplikasi terenkripsi TLS |

## `ufw` Firewall Baseline
Rules firewall ditetapkan oleh `script/ufw-setup.sh` dan harus memenuhi prinsip:
- Default `deny incoming`
- Default `allow outgoing`
- Hanya `22/tcp`, `80/tcp`, dan `443/tcp` yang diizinkan
- SSH dapat ditingkatkan dengan pembatasan IP menggunakan `ALLOW_SSH_FROM`

## Pola Lalu Lintas
1. Administrator internal terhubung ke host melalui SSH port 22.
2. Permintaan HTTP port 80 dapat diarahkan ke HTTPS untuk aplikasi frontend.
3. Permintaan aplikasi terenkripsi melewati port 443.

## Observabilitas Jaringan
- Melihat port terbuka:
  ```bash
  sudo ss -tulpn
  ```
- Status firewall:
  ```bash
  sudo ufw status verbose
  ```
- Resolusi DNS:
  ```bash
  dig google.com
  ```
- Pelacakan rute paket:
  ```bash
  traceroute 8.8.8.8
  ```

## Validasi Keamanan Transit
Pastikan tidak ada port lain yang terbuka selain yang diizinkan dengan:
```bash
sudo ss -tulpn | grep -E 'LISTEN'
```
Kemudian verifikasi bahwa `ufw` aktif dan menerapkan aturan yang benar.
