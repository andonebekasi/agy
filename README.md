<div align="center">
  <img src="assets/gemini-logo.svg" alt="Gemini Logo" width="84" height="84" />
  <h1>Antigravity CLI (<code>agy</code> / <code>gemini</code>) Installer</h1>
  <p>
    Script instalasi otomatis <strong>Google Antigravity CLI</strong> untuk <strong>semua distro Linux</strong> dan <strong>semua versi Windows</strong>.<br />
    Cukup salin dan jalankan perintah <code>curl</code> sesuai sistem operasi Anda.
  </p>
  <p>
    <img src="https://img.shields.io/badge/Linux-Semua%20Distro%20(glibc)-FCC624?style=flat-square&logo=linux&logoColor=black" alt="Linux" />
    <img src="https://img.shields.io/badge/Windows-7%20%7C%208%20%7C%2010%20%7C%2011%20%7C%20Server-0078D6?style=flat-square&logo=windows&logoColor=white" alt="Windows" />
    <img src="https://img.shields.io/badge/Command-agy%20%7C%20gemini-4285F4?style=flat-square&logo=googlegemini&logoColor=white" alt="agy and gemini" />
  </p>
</div>

---

## Apa Itu Repo Ini?

Repo ini menyediakan installer otomatis untuk memasang **Google Antigravity CLI** sehingga Anda bisa memanggilnya dari terminal dengan perintah `agy` maupun `gemini`:

- **Otomatis cek arsitektur & kompatibilitas** (`x64/AMD64` dan `ARM64`).
- **Otomatis pasang dependensi yang kurang** di Linux (`curl`, `tar`, `coreutils`, `ca-certificates`) menggunakan `apt`, `dnf`, `microdnf`, `yum`, `pacman`, atau `zypper`.
- **Otomatis menambahkan alias/symlink `gemini`** yang mengarah ke `agy`.
- **Otomatis mengatur `PATH`** agar perintah `agy` dan `gemini` langsung bisa dipakai dari terminal mana saja.
- **Tersedia Mode Menu Interaktif (`--menu` / `-Menu`)** jika Anda ingin memilih opsi instalasi secara langsung dari terminal.

### Alur Singkat (3 Langkah)

1. **Install** — Pilih dan jalankan salah satu perintah `curl` di bawah (Linux atau Windows).
2. **Verifikasi** — Jalankan `agy --version` dan `gemini --version`.
3. **Login** — Jalankan `agy login` (atau `agy login --no-browser` jika lewat SSH/server tanpa browser).

---

## Panduan Memilih Mode Instalasi

Bingung pilih yang mana? Gunakan tabel berikut sebagai acuan:

| Kebutuhan | Opsi | Keterangan |
| :--- | :--- | :--- |
| **Pemakaian normal (disarankan)** | **Default (User-level)** | Install hanya untuk user aktif, **tidak butuh `sudo` / Admin**. |
| **Untuk semua user di 1 komputer/server** | **System-wide** | Install ke folder sistem (`/usr/local/bin` atau `Program Files`), **butuh `sudo` / Admin**. |
| **Update / perbaiki instalasi rusak** | **Force Reinstall** | Menimpa binary `agy` / `gemini` yang sudah ada dengan versi terbaru. |
| **Ingin memilih langsung lewat menu** | **Mode Interaktif** | Menampilkan menu angka `1-6` agar tinggal pilih saat script berjalan. |
| **Hanya ingin perintah `agy` saja** | **Tanpa `gemini`** | Tidak membuat symlink/alias `gemini`. |

---

## 1. Linux (Semua Distro)

Mendukung **Ubuntu, Debian, Linux Mint, Pop!_OS, Kali, Fedora, RHEL, Rocky Linux, AlmaLinux, CentOS, Arch Linux, Manjaro, EndeavourOS, openSUSE**, serta distro Linux berbasis `glibc` lainnya (`x86_64/amd64` dan `arm64/aarch64`).

> **Catatan:** Distro berbasis `musl` seperti **Alpine Linux** tidak didukung oleh binary resmi Antigravity CLI karena membutuhkan `glibc`.

### Mode Interaktif (Tinggal Pilih Menu)

```bash
curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.sh | bash -s -- --menu
```

### Langsung Install (Tinggal Pilih Opsi)

- **Default — User-level (`~/.local/bin`, tanpa `sudo`, pasang `agy` + `gemini`):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.sh | bash
  ```

- **System-wide (`/usr/local/bin`, semua user, pakai `sudo`):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.sh | bash -s -- --system
  ```

- **Update / Force Reinstall (User-level):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.sh | bash -s -- --force
  ```

- **Update / Force Reinstall (System-wide):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.sh | bash -s -- --system --force
  ```

- **Hanya `agy` tanpa symlink `gemini`:**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.sh | bash -s -- --no-gemini
  ```

- **Install ke folder custom (contoh: `/opt/bin`):**
  ```bash
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.sh | bash -s -- --dir /opt/bin
  ```

- **Official One-liner Antigravity (`agy` saja):**
  ```bash
  curl -fsSL https://antigravity.google/cli/install.sh | bash
  ```

---

## 2. Windows (Semua Versi)

Mendukung **Windows 10, Windows 11, Windows Server 2016/2019/2022/2025** (`x64/AMD64` & `ARM64`) lewat **CMD**, **Windows PowerShell 5.1**, maupun **PowerShell 7+**, serta **Windows 7 / 8 / 8.1 / Server 2012 R2** (via PowerShell + TLS 1.2).

> **Kenapa di PowerShell pakai `curl.exe` bukan `curl`?**  
> Di **Windows PowerShell 5.1**, kata `curl` adalah alias bawaan untuk `Invoke-WebRequest` yang parameternya berbeda dengan `curl` asli. Gunakan **`curl.exe`** (atau `irm`) agar perintah berjalan di semua versi Windows.

### A. Via CMD (`cmd.exe`)

- **Mode Interaktif (Tinggal Pilih Menu):**
  ```cmd
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.ps1 -o "%TEMP%\install-agy.ps1" && powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\install-agy.ps1" -Menu & del "%TEMP%\install-agy.ps1"
  ```

- **Default — User-level (`%LOCALAPPDATA%\agy\bin`, tanpa Admin, pasang `agy` + `gemini`):**
  ```cmd
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.ps1 -o "%TEMP%\install-agy.ps1" && powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\install-agy.ps1" & del "%TEMP%\install-agy.ps1"
  ```

- **System-wide (`%ProgramFiles%\Antigravity\bin`, jalankan CMD sebagai Administrator):**
  ```cmd
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.ps1 -o "%TEMP%\install-agy.ps1" && powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\install-agy.ps1" -System & del "%TEMP%\install-agy.ps1"
  ```

- **Update / Force Reinstall:**
  ```cmd
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.ps1 -o "%TEMP%\install-agy.ps1" && powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\install-agy.ps1" -Force & del "%TEMP%\install-agy.ps1"
  ```

### B. Via PowerShell (`powershell.exe` / `pwsh.exe`)

- **Mode Interaktif (Tinggal Pilih Menu):**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.ps1 -o "$env:TEMP\install-agy.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\install-agy.ps1" -Menu; Remove-Item "$env:TEMP\install-agy.ps1" -Force -ErrorAction SilentlyContinue
  ```

- **Default — User-level (`curl.exe` one-liner):**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.ps1 | powershell -NoProfile -ExecutionPolicy Bypass -Command -
  ```

- **Windows Versi Lama tanpa `curl.exe` (Windows 7 / 8 / 8.1 / Server 2012 R2 / 2016):**
  ```powershell
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; irm https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.ps1 | iex
  ```

- **System-wide (`%ProgramFiles%\Antigravity\bin`, buka PowerShell sebagai Administrator):**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.ps1 -o "$env:TEMP\install-agy.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\install-agy.ps1" -System; Remove-Item "$env:TEMP\install-agy.ps1" -Force -ErrorAction SilentlyContinue
  ```

- **Update / Force Reinstall:**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.ps1 -o "$env:TEMP\install-agy.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\install-agy.ps1" -Force; Remove-Item "$env:TEMP\install-agy.ps1" -Force -ErrorAction SilentlyContinue
  ```

- **Hanya `agy.exe` tanpa alias `gemini.exe`:**
  ```powershell
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.ps1 -o "$env:TEMP\install-agy.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\install-agy.ps1" -NoGemini; Remove-Item "$env:TEMP\install-agy.ps1" -Force -ErrorAction SilentlyContinue
  ```

- **Official One-liner Antigravity (`agy` saja):**
  ```powershell
  irm https://antigravity.google/cli/install.ps1 | iex
  ```

### C. Via Git Bash / WSL di Windows

- **Git Bash / MSYS2:**
  ```bash
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-agy.ps1 | powershell.exe -NoProfile -ExecutionPolicy Bypass -Command -
  ```
- **WSL (Ubuntu/Debian/dll. di Windows):** Gunakan perintah **Linux** di bagian 1.

---

## 3. Verifikasi, Login & Pemakaian Singkat

Setelah instalasi selesai (jika perintah belum dikenali, tutup lalu buka ulang terminal Anda):

```bash
# 1. Cek versi
agy --version
gemini --version

# 2. Login dengan akun Google / Google Workspace
agy login

# (Opsional) Login di server / SSH tanpa browser
agy login --no-browser
```

**Contoh pemakaian sehari-hari:**

```bash
# Masuk ke folder project lalu buka mode chat interaktif
cd /path/ke/project
agy        # atau: gemini

# Jalankan 1 perintah langsung tanpa masuk mode interaktif
agy -p "Jelaskan struktur project ini"
```

---

## 4. Installer Tambahan: GitHub Copilot CLI & Claude Code CLI

Repo ini juga menyediakan script installer otomatis via `curl` (Bash untuk Linux & PowerShell/CMD untuk Windows) untuk **GitHub Copilot CLI** (`copilot`) dan **Claude Code CLI** (`claude`).

### A. GitHub Copilot CLI (`copilot`)

#### 1) Install via `curl` dari Repo

- **Linux (Bash):**
  ```bash
  # Default (User-level ~/.local/bin)
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash

  # Mode Interaktif
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash -s -- --menu

  # System-wide (/usr/local/bin)
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash -s -- --system

  # Install via npm (@github/copilot) atau Prerelease
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash -s -- --npm
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.sh | bash -s -- --prerelease
  ```

- **Windows (PowerShell):**
  ```powershell
  # Default (via WinGet, fallback ke npm)
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.ps1 | powershell -NoProfile -ExecutionPolicy Bypass -Command -

  # Mode Interaktif
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.ps1 -o "$env:TEMP\install-copilot.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\install-copilot.ps1" -Menu; Remove-Item "$env:TEMP\install-copilot.ps1" -Force -ErrorAction SilentlyContinue
  ```

- **Windows (CMD):**
  ```cmd
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-copilot.ps1 -o "%TEMP%\install-copilot.ps1" && powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\install-copilot.ps1" & del "%TEMP%\install-copilot.ps1"
  ```

#### 2) Verifikasi, Login & Pemakaian (`copilot`)

```bash
# 1. Cek versi
copilot --version

# 2. Masuk ke folder project & jalankan Copilot CLI
cd /path/ke/project
copilot
```

- **Login:** Di dalam sesi `copilot`, jalankan `/login`, lalu buka URL `https://github.com/login/device` di browser dan masukkan kode device yang tampil. Untuk server/CI tanpa browser, bisa juga set `export GH_TOKEN="github_pat_xxxx"`.
- **One-shot prompt (non-interaktif):**
  ```bash
  copilot -p "Jelaskan struktur project ini"
  ```

---

### B. Claude Code CLI (`claude`)

#### 1) Install via `curl` dari Repo

- **Linux (Bash):**
  ```bash
  # Default (channel: stable)
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.sh | bash

  # Mode Interaktif
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.sh | bash -s -- --menu

  # Channel latest + force update
  curl -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.sh | bash -s -- --channel latest --force
  ```

- **Windows (PowerShell):** *(disarankan sudah terpasang [Git for Windows](https://git-scm.com/downloads))*
  ```powershell
  # Default (channel: stable)
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.ps1 | powershell -NoProfile -ExecutionPolicy Bypass -Command -

  # Mode Interaktif
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.ps1 -o "$env:TEMP\install-claude.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\install-claude.ps1" -Menu; Remove-Item "$env:TEMP\install-claude.ps1" -Force -ErrorAction SilentlyContinue
  ```

- **Windows (CMD):**
  ```cmd
  curl.exe -fsSL https://raw.githubusercontent.com/andonebekasi/agy/main/install-claude.ps1 -o "%TEMP%\install-claude.ps1" && powershell -NoProfile -ExecutionPolicy Bypass -File "%TEMP%\install-claude.ps1" & del "%TEMP%\install-claude.ps1"
  ```

#### 2) Verifikasi, Login & Pemakaian (`claude`)

```bash
# 1. Cek versi
claude --version

# 2. Masuk ke folder project & jalankan Claude Code CLI
cd /path/ke/project
claude
```

- **Login:** Pada pemakaian pertama (atau lewat `/login` di dalam sesi), pilih akun **Claude (Pro/Max/Team/Enterprise)** atau **Anthropic Console**, lalu selesaikan autentikasi browser. Untuk server/CI tanpa browser, bisa juga set `export ANTHROPIC_API_KEY="sk-ant-xxxx"`.
- **One-shot prompt (non-interaktif):**
  ```bash
  claude -p "Jelaskan struktur project ini"
  ```

---

## Dokumentasi Lengkap

- Panduan detail Antigravity CLI Linux: [HOWTO-AGY.md](HOWTO-AGY.md)
- Panduan detail Antigravity CLI Windows: [HOWTO-AGY-WINDOWS.md](HOWTO-AGY-WINDOWS.md)
- Panduan detail GitHub Copilot CLI (Install, Login & Penggunaan): [HOWTO-COPILOT.md](HOWTO-COPILOT.md)
- Panduan detail Claude Code CLI (Install, Login & Penggunaan): [HOWTO-CLAUDE.md](HOWTO-CLAUDE.md)
