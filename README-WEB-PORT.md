# GrowServer WebRTC Cloud Gaming Setup

Menjalankan **client Growtopia PC asli (`Growtopia.exe`)** di dalam container Linux (Wine + Xvfb + Openbox + PulseAudio + Neko WebRTC) yang terhubung langsung ke **StileDevs/GrowServer** tanpa modifikasi protokol ENet/UDP maupun game clone.

## Struktur Komponen

- **`growserver`** ([docker/growserver/Dockerfile](docker/growserver/Dockerfile)): Menjalankan `GrowServer` (Bun) dan `Caddy` (HTTPS internal untuk `server_data.php`, `login.growserver.test`, dan `cdn.growserver.test`).
- **`gt-web-client`** ([docker/gt-client/Dockerfile](docker/gt-client/Dockerfile)): Menjalankan `Growtopia.exe` via Wine dalam mode fullscreen borderless dan men-stream tampilan + audio ke browser melalui WebRTC (`ghcr.io/m1k1o/neko/base`).
- **`web-portal`** ([web-portal/Dockerfile](web-portal/Dockerfile)): Landing page + reverse proxy Caddy di port `3000` yang memeriksa status `GrowServer` (`/api/health`) dan mem-proxy stream WebRTC di `/stream/` dalam satu origin.

## 1. Menyiapkan File Client Growtopia PC (`./client-files/`)

1. Buat folder `client-files` di root proyek:
   ```bash
   mkdir -p client-files
   ```
2. Salin seluruh isi folder instalasi **Growtopia PC** (dari Windows, biasanya di `%LocalAppData%\Growtopia`) ke dalam `./client-files/`:
   - Pastikan `./client-files/Growtopia.exe` beserta folder `cache/`, `audio/`, `interface/`, dan DLL pendukungnya berada di dalamnya.

## 2. Menjalankan Container (`docker compose up -d`)

Jalankan kedua service dari root proyek:

```bash
docker compose up -d --build
```

Untuk melihat log startup (termasuk proses setup awal `GrowServer` dan impor sertifikat Caddy di `gt-web-client`):

```bash
docker compose logs -f
```

## 3. Akses dari Browser

1. Buka **Web Portal** di browser:
   ```text
   http://localhost:3000
   ```
   Portal akan menampilkan status live `GrowServer`, panduan kontrol, dan tombol **"Play Growtopia in Browser"** yang membuka stream WebRTC secara fullscreen (otomatis terautentikasi menggunakan `NEKO_PASSWORD` dari `docker-compose.yml`).
2. Alternatif akses langsung ke UI Neko (tanpa wrapper portal): `http://localhost:8080` (password default: `growtopia`).
3. Jika deploy di VPS/server remote, set `NEKO_NAT1TO1=<IP_PUBLIC_SERVER>` sebelum menjalankan `docker compose up -d` agar koneksi UDP WebRTC (`52000-52100/udp`) mengarah ke IP publik server.

## Catatan

- Entrypoint `gt-web-client` ([docker/gt-client/entrypoint.sh](docker/gt-client/entrypoint.sh)) otomatis memetakan `growtopia1.com`, `growtopia2.com`, `www.growtopia1.com`, `www.growtopia2.com`, `login.growserver.test`, dan `cdn.growserver.test` ke IP container `growserver`, serta mengimpor root CA internal Caddy ke trust store Linux dan Wine.
- Untuk menghentikan seluruh container secara aman:
  ```bash
  docker compose down
  ```
