# Panduan Install & Login Antigravity CLI (`agy` / `gemini`) di Windows

Panduan ini menjelaskan cara instalasi otomatis dan login Google Antigravity CLI (`agy` / `gemini`) di semua versi Windows modern (**Windows 10**, **Windows 11**, **Windows Server 2016/2019/2022+**) pada arsitektur **x64 (AMD64)** maupun **ARM64**, menggunakan **Windows PowerShell 5.1** atau **PowerShell 7+**.

---

## 1. Cara Install

### Opsi A — Menggunakan Script Otomatis (`install-agy.ps1`)

Buka **PowerShell**, masuk ke folder tempat script berada, lalu jalankan:

```powershell
powershell -ExecutionPolicy Bypass -File .\install-agy.ps1
```

> **Catatan:** Flag `-ExecutionPolicy Bypass` digunakan agar script dapat dijalankan meskipun kebijakan eksekusi PowerShell default di Windows masih `Restricted`.

Opsi tambahan:
- **Install system-wide (`%ProgramFiles%\Antigravity\bin`)** *(buka PowerShell sebagai Administrator)*:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\install-agy.ps1 -System
  ```
- **Install ulang / timpa versi lama**:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\install-agy.ps1 -Force
  ```
- **Install ke folder tertentu**:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\install-agy.ps1 -Dir "C:\Tools\agy"
  ```
- **Tanpa alias `gemini.exe`** (hanya `agy.exe`):
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\install-agy.ps1 -NoGemini
  ```
- **Tanpa mengubah environment variable `PATH`**:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\install-agy.ps1 -NoPath
  ```

### Opsi B — One-liner Resmi Antigravity

Jika hanya ingin memasang `agy` secara langsung tanpa script tambahan:

```powershell
irm https://antigravity.google/cli/install.ps1 | iex
```

> Lokasi binary default: `%LOCALAPPDATA%\agy\bin\agy.exe`. Jika command belum dikenali setelah instalasi, tutup lalu buka kembali jendela PowerShell/Terminal Anda.

### Verifikasi Instalasi

```powershell
agy --version
gemini --version
```

---

## 2. Cara Login

### A. Login dari PowerShell / Terminal Lokal (Ada Browser)

1. Jalankan:
   ```powershell
   agy login
   ```
   *(Atau langsung jalankan `agy` / `gemini` pada pemakaian pertama.)*
2. Pilih metode login:
   - **Akun Google Personal / Google Workspace / Google Cloud**: pilih **Continue with Google**, lalu selesaikan login di browser yang terbuka otomatis.
   - **Enterprise SSO (BYOID / Workforce Identity Federation)**: pilih **Use Advanced SSO**, masukkan URL/path endpoint SSO dari admin organisasi Anda, lalu selesaikan login di browser.
3. Setelah berhasil, kredensial tersimpan aman di sistem Windows sehingga sesi berikutnya otomatis terautentikasi.

### B. Login di Windows Server / SSH / Headless (Tanpa Browser)

Jika menjalankan `agy` lewat SSH atau Windows Server Core tanpa GUI/browser:

```powershell
agy login --no-browser
```

1. CLI akan menampilkan **URL login**.
2. Buka URL tersebut di browser perangkat lokal Anda dan login dengan akun Google Anda.
3. Salin **authorization code** yang muncul, lalu tempel (paste) kembali ke terminal SSH/Server dan tekan `Enter`.

### C. Cek Status Login & Ganti Akun

- **Cek status login** (exit code `0` jika sudah login, `1` jika belum):
  ```powershell
  agy login --status
  ```
- **Logout / ganti akun**:
  Jalankan `/logout` di dalam TUI `agy`, lalu login ulang dengan `agy login`.

---

## 3. Cara Pakai Singkat

```powershell
# Masuk ke folder project lalu jalankan TUI interaktif
cd C:\path\ke\project
agy        # atau: gemini

# Jalankan satu prompt langsung (non-interaktif)
agy -p "Jelaskan struktur project ini"

# Cek kuota / pemakaian (ketik di dalam TUI agy)
/usage

# Keluar dari TUI
# Tekan Ctrl+D atau ketik /exit
```
