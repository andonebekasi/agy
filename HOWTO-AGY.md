# Panduan Install & Login Antigravity CLI (`agy` / `gemini`) di Linux

Panduan ini menjelaskan cara instalasi otomatis dan login Google Antigravity CLI (`agy` / `gemini`) di semua distro Linux berbasis `glibc` (Ubuntu, Debian, Fedora, RHEL/Rocky/Alma, Arch, openSUSE, dll).

---

## 1. Cara Install

### Opsi A — Menggunakan Script Otomatis (`install-agy.sh`)

```bash
chmod +x install-agy.sh
./install-agy.sh
```

Opsi tambahan:
- **Install system-wide (`/usr/local/bin`)**:
  ```bash
  ./install-agy.sh --system
  ```
- **Install ulang / timpa versi lama**:
  ```bash
  ./install-agy.sh --force
  ```
- **Install ke folder tertentu**:
  ```bash
  ./install-agy.sh --dir /opt/bin
  ```
- **Tanpa symlink `gemini`** (hanya `agy`):
  ```bash
  ./install-agy.sh --no-gemini
  ```

### Opsi B — One-liner Resmi Antigravity

Jika hanya ingin memasang `agy` secara langsung:

```bash
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

> Lokasi binary default: `~/.local/bin/agy`. Jika command belum dikenali, muat ulang shell Anda atau jalankan:
> ```bash
> export PATH="$HOME/.local/bin:$PATH"
> ```

### Verifikasi Instalasi

```bash
agy --version
gemini --version
```

---

## 2. Cara Login

### A. Login dari Terminal Lokal (Ada Browser)

1. Jalankan:
   ```bash
   agy login
   ```
   *(Atau langsung jalankan `agy` / `gemini` pada pemakaian pertama.)*
2. Pilih metode login:
   - **Akun Google Personal / Google Workspace / Google Cloud**: pilih **Continue with Google**, lalu selesaikan login di browser yang terbuka otomatis.
   - **Enterprise SSO (BYOID / Workforce Identity Federation)**: pilih **Use Advanced SSO**, masukkan URL/path endpoint SSO dari admin organisasi Anda, lalu selesaikan login di browser.
3. Setelah berhasil, token tersimpan aman di keyring sistem (Linux Secret Service / D-Bus) sehingga sesi berikutnya otomatis terautentikasi.

### B. Login di Server / SSH / Headless (Tanpa Browser)

Jika menjalankan `agy` lewat SSH atau server tanpa GUI:

```bash
agy login --no-browser
```

1. CLI akan menampilkan **URL login**.
2. Buka URL tersebut di browser perangkat lokal Anda dan login dengan akun Google Anda.
3. Salin **authorization code** yang muncul, lalu tempel (paste) kembali ke terminal SSH dan tekan `Enter`.

### C. Cek Status Login & Ganti Akun

- **Cek status login** (exit code `0` jika sudah login, `1` jika belum):
  ```bash
  agy login --status
  ```
- **Logout / ganti akun**:
  Jalankan `/logout` di dalam TUI `agy`, lalu login ulang dengan `agy login`.

---

## 3. Cara Pakai Singkat

```bash
# Masuk ke folder project lalu jalankan TUI interaktif
cd /path/ke/project
agy        # atau: gemini

# Jalankan satu prompt langsung (non-interaktif)
agy -p "Jelaskan struktur project ini"

# Cek kuota / pemakaian
# (ketik di dalam TUI agy)
/usage

# Keluar dari TUI
# Tekan Ctrl+D atau ketik /exit
```
