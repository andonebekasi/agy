# Panduan Install, Login & Penggunaan GitHub Copilot CLI (`copilot`)

Panduan ini menjelaskan cara instalasi otomatis **GitHub Copilot CLI** (`copilot`) dari repo ini menggunakan `curl` (Linux & Windows), cara login dengan akun GitHub Copilot, serta contoh penggunaannya sehari-hari.

---

## 1. Cara Install via `curl` dari Repo

### A. Linux (Semua Distro)

- **Default — User-level (`~/.local/bin`, tanpa `sudo`):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash
  ```

- **Mode Interaktif (pilih opsi lewat menu):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash -s -- --menu
  ```

- **System-wide (`/usr/local/bin`, pakai `sudo`):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash -s -- --system
  ```

- **Force Reinstall / Update:**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash -s -- --force
  ```

- **Install via `npm` (`@github/copilot`, butuh Node.js 22+):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash -s -- --npm
  ```

- **Install versi Prerelease (via `npm`):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash -s -- --prerelease
  ```

- **Install ke folder custom (contoh: `/opt/bin`):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash -s -- --dir /opt/bin
  ```

---

### B. Windows (PowerShell & CMD)

#### Via PowerShell (`powershell.exe` / `pwsh.exe`)

- **Default (via WinGet `GitHub.Copilot`, fallback otomatis ke `npm`):**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.ps1 | powershell -NoProfile -ExecutionPolicy Bypass -Command -
  ```

- **Mode Interaktif (pilih opsi lewat menu):**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.ps1 -o "$env:TEMP\install-copilot.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\install-copilot.ps1" -Menu; Remove-Item "$env:TEMP\install-copilot.ps1" -Force -ErrorAction SilentlyContinue
  ```

- **Versi Prerelease:**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.ps1 -o "$env:TEMP\install-copilot.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\install-copilot.ps1" -Prerelease; Remove-Item "$env:TEMP\install-copilot.ps1" -Force -ErrorAction SilentlyContinue
  ```

- **Install via `npm` (`@github/copilot`):**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.ps1 -o "$env:TEMP\install-copilot.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\install-copilot.ps1" -UseNpm; Remove-Item "$env:TEMP\install-copilot.ps1" -Force -ErrorAction SilentlyContinue
  ```

#### Via CMD (`cmd.exe`)

- **Default:**
  ```cmd
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.ps1 -o "%TEMP%\install-copilot.ps1" && powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\install-copilot.ps1" & del "%TEMP%\install-copilot.ps1"
  ```

- **Mode Interaktif:**
  ```cmd
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.ps1 -o "%TEMP%\install-copilot.ps1" && powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\install-copilot.ps1" -Menu & del "%TEMP%\install-copilot.ps1"
  ```

### Verifikasi Instalasi

```bash
copilot --version
```

> Jika perintah belum dikenali setelah instalasi, tutup lalu buka ulang terminal Anda (atau di Linux jalankan `export PATH="$HOME/.local/bin:$PATH"`).

---

## 2. Cara Login

GitHub Copilot CLI memerlukan langganan **GitHub Copilot** yang aktif (Free, Pro, Pro+, Business, atau Enterprise).

### A. Login Interaktif (Disarankan)

1. Jalankan `copilot` di terminal:
   ```bash
   copilot
   ```
2. Jika belum login, jalankan perintah slash `/login` di dalam sesi Copilot CLI (atau ikuti prompt login yang muncul).
3. CLI akan menampilkan **one-time device code** dan URL `https://github.com/login/device`.
4. Buka URL tersebut di browser (bisa di komputer lokal maupun perangkat lain jika lewat SSH/headless), masukkan kode, lalu klik **Authorize**.

### B. Login Menggunakan Personal Access Token (CI/Server/Headless)

Anda juga bisa mengautentikasi menggunakan token GitHub yang memiliki permission **Copilot Requests**:

- **Linux / macOS:**
  ```bash
  export GH_TOKEN="github_pat_xxxx"
  # atau
  export GITHUB_TOKEN="github_pat_xxxx"
  ```
- **Windows (PowerShell):**
  ```powershell
  $env:GH_TOKEN = "github_pat_xxxx"
  ```

---

## 3. Cara Penggunaan

### Mode Interaktif (Chat di Folder Project)

```bash
cd /path/ke/project
copilot
```

Di dalam mode interaktif, Anda bisa menggunakan beberapa perintah slash penting:
- `/login` — Login atau ganti akun GitHub.
- `/model` — Memilih model AI yang digunakan.
- `/help` — Melihat daftar perintah yang tersedia.
- `/exit` atau `Ctrl+C` — Keluar dari CLI.

### Mode Non-Interaktif (One-shot Prompt)

```bash
# Jalankan satu perintah langsung tanpa masuk ke mode interaktif
copilot -p "Jelaskan struktur project ini dan cara menjalankannya"
```
