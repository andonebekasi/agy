# Panduan Install, Login & Penggunaan Claude Code CLI (`claude`)

Panduan ini menjelaskan cara instalasi otomatis **Claude Code CLI** (`claude`) dari repo ini menggunakan `curl` (Linux & Windows), cara login dengan akun Claude / Anthropic API, serta contoh penggunaannya sehari-hari.

---

## 1. Cara Install via `curl` dari Repo

### A. Linux (Semua Distro)

- **Default (Channel `stable`):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.sh | bash
  ```

- **Mode Interaktif (pilih opsi lewat menu):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.sh | bash -s -- --menu
  ```

- **Channel `latest` + Force Update:**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.sh | bash -s -- --channel latest --force
  ```

- **Install versi spesifik (contoh: `2.1.0`):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.sh | bash -s -- --channel 2.1.0 --force
  ```

---

### B. Windows (PowerShell & CMD)

> **Catatan:** Di Windows, Claude Code CLI merekomendasikan [Git for Windows](https://git-scm.com/downloads) agar tersedia Git Bash di sistem.

#### Via PowerShell (`powershell.exe` / `pwsh.exe`)

- **Default (Channel `stable`):**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.ps1 | powershell -NoProfile -ExecutionPolicy Bypass -Command -
  ```

- **Mode Interaktif (pilih opsi lewat menu):**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.ps1 -o "$env:TEMP\install-claude.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\install-claude.ps1" -Menu; Remove-Item "$env:TEMP\install-claude.ps1" -Force -ErrorAction SilentlyContinue
  ```

- **Channel `latest` + Force Update:**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.ps1 -o "$env:TEMP\install-claude.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\install-claude.ps1" -Channel latest -Force; Remove-Item "$env:TEMP\install-claude.ps1" -Force -ErrorAction SilentlyContinue
  ```

#### Via CMD (`cmd.exe`)

- **Default:**
  ```cmd
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.ps1 -o "%TEMP%\install-claude.ps1" && powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\install-claude.ps1" & del "%TEMP%\install-claude.ps1"
  ```

- **Mode Interaktif:**
  ```cmd
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.ps1 -o "%TEMP%\install-claude.ps1" && powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\install-claude.ps1" -Menu & del "%TEMP%\install-claude.ps1"
  ```

### Verifikasi Instalasi

```bash
claude --version
```

> Jika perintah belum dikenali setelah instalasi, tutup lalu buka ulang terminal Anda (atau di Linux jalankan `export PATH="$HOME/.local/bin:$PATH"`).

---

## 2. Cara Login

Claude Code CLI mendukung akun **Claude (Pro, Max, Team, Enterprise)** maupun **Anthropic Console API**.

### A. Login via Browser (Akun Claude / Console)

1. Jalankan `claude` di terminal (atau jalankan `/login` di dalam sesi Claude):
   ```bash
   claude
   ```
2. Pada pemakaian pertama, pilih metode login:
   - **Claude account with subscription** (Claude Pro / Max / Team / Enterprise)
   - **Anthropic Console account** (API billing / pay-as-you-go)
3. CLI akan membuka browser (atau menampilkan URL login jika di server/SSH tanpa GUI). Login ke akun Anda, lalu salin/konfirmasi kode otorisasi jika diminta.

### B. Login Menggunakan API Key (Server / CI / Headless)

Jika ingin menggunakan API key langsung tanpa login browser:

- **Linux / macOS:**
  ```bash
  export ANTHROPIC_API_KEY="sk-ant-xxxx"
  ```
- **Windows (PowerShell):**
  ```powershell
  $env:ANTHROPIC_API_KEY = "sk-ant-xxxx"
  ```

### C. Ganti Akun / Logout

Di dalam sesi interaktif `claude`, jalankan:
- `/login` — Login ulang atau ganti akun.
- `/logout` — Keluar dari akun aktif.

---

## 3. Cara Penggunaan

### Mode Interaktif (Chat di Folder Project)

```bash
cd /path/ke/project
claude
```

Perintah slash yang sering digunakan di dalam sesi:
- `/help` — Melihat daftar perintah yang tersedia.
- `/model` — Memilih model Claude yang digunakan.
- `/compact` — Meringkas riwayat percakapan untuk menghemat context.
- `/clear` — Menghapus percakapan saat ini dan mulai sesi baru.
- `/exit` — Keluar dari Claude Code CLI.

### Mode Non-Interaktif (One-shot Prompt)

```bash
# Jalankan satu perintah langsung tanpa masuk ke mode interaktif
claude -p "Jelaskan struktur project ini dan temukan potensi bug"
```
