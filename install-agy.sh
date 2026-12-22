#!/usr/bin/env bash
#
# Automated installer for Google Antigravity CLI (agy / gemini) on Linux.
# Supports Debian/Ubuntu (apt), Fedora/RHEL/Rocky/Alma (dnf/yum),
# Arch/Manjaro (pacman), openSUSE (zypper), and generic glibc Linux distros.
#

set -euo pipefail

OFFICIAL_INSTALLER_URL="https://antigravity.google/cli/install.sh"
TARGET_DIR="${HOME}/.local/bin"
USE_SYSTEM=false
FORCE_INSTALL=false
CREATE_GEMINI_SYMLINK=true
UPDATE_PATH=true
INTERACTIVE_MENU=false

# Colors (disabled if stdout is not a TTY)
if [ -t 1 ]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    NC='\033[0m'
else
    RED=''
    GREEN=''
    YELLOW=''
    BLUE=''
    NC=''
fi

info()    { echo -e "${BLUE}[INFO]${NC} $*"; }
success() { echo -e "${GREEN}[OK]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*" >&2; }
error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

show_usage() {
    cat <<EOF
Automated installer for Google Antigravity CLI (agy / gemini) on Linux.

Usage: $(basename "$0") [options]

Options:
  -d, --dir <path>   Custom installation directory (default: ~/.local/bin)
      --system       Install system-wide to /usr/local/bin (uses sudo if needed)
  -f, --force        Reinstall even if agy is already installed
      --no-gemini    Do not create the 'gemini' symlink pointing to 'agy'
      --no-path      Do not modify shell rc files (~/.bashrc, ~/.zshrc, ~/.profile)
  -m, --menu         Launch interactive menu to choose installation mode
  -h, --help         Show this help message

Examples:
  ./$(basename "$0")
  ./$(basename "$0") --system --force
  ./$(basename "$0") --dir /opt/bin
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        -d|--dir)
            if [ -z "${2:-}" ]; then
                error "Missing path for $1"
                exit 1
            fi
            TARGET_DIR="$2"
            shift 2
            ;;
        --system)
            USE_SYSTEM=true
            TARGET_DIR="/usr/local/bin"
            shift
            ;;
        -f|--force)
            FORCE_INSTALL=true
            shift
            ;;
        --no-gemini)
            CREATE_GEMINI_SYMLINK=false
            shift
            ;;
        --no-path)
            UPDATE_PATH=false
            shift
            ;;
        -m|--menu)
            INTERACTIVE_MENU=true
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

run_as_root() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo >/dev/null 2>&1; then
        sudo "$@"
    elif command -v doas >/dev/null 2>&1; then
        doas "$@"
    else
        error "Root privileges are required for '$*', but neither sudo nor doas is installed."
        exit 1
    fi
}

check_environment() {
    info "Checking system compatibility..."

    if [ "$(uname -s)" != "Linux" ]; then
        error "This script is intended for Linux. Detected: $(uname -s)"
        exit 1
    fi

    local arch
    arch="$(uname -m)"
    case "$arch" in
        x86_64|amd64|arm64|aarch64) ;;
        *)
            error "Unsupported CPU architecture: $arch (requires x86_64/amd64 or arm64/aarch64)"
            exit 1
            ;;
    esac

    # Official agy Linux binaries require glibc (musl/Alpine is not supported).
    local ldd_out
    ldd_out="$(ldd /bin/ls 2>&1 || true)"
    if [ -f /lib/libc.musl-x86_64.so.1 ] || [ -f /lib/libc.musl-aarch64.so.1 ] || [[ "$ldd_out" == *musl* ]]; then
        error "musl-based Linux (e.g., Alpine Linux) is not supported by Antigravity CLI; glibc is required."
        exit 1
    fi

    success "Compatible Linux environment detected ($arch, glibc)."
}

install_dependencies() {
    local missing=()

    if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
        missing+=("curl")
    fi
    if ! command -v tar >/dev/null 2>&1; then
        missing+=("tar")
    fi
    if ! command -v sha512sum >/dev/null 2>&1; then
        missing+=("coreutils")
    fi

    if [ "${#missing[@]}" -eq 0 ]; then
        return 0
    fi

    info "Installing missing prerequisites: ${missing[*]}..."

    if command -v apt-get >/dev/null 2>&1; then
        run_as_root apt-get update -qq
        run_as_root apt-get install -y -qq ca-certificates "${missing[@]}"
    elif command -v dnf >/dev/null 2>&1; then
        run_as_root dnf install -y -q ca-certificates "${missing[@]}"
    elif command -v microdnf >/dev/null 2>&1; then
        run_as_root microdnf install -y ca-certificates "${missing[@]}"
    elif command -v yum >/dev/null 2>&1; then
        run_as_root yum install -y -q ca-certificates "${missing[@]}"
    elif command -v pacman >/dev/null 2>&1; then
        run_as_root pacman -Sy --noconfirm --needed ca-certificates "${missing[@]}"
    elif command -v zypper >/dev/null 2>&1; then
        run_as_root zypper --non-interactive install ca-certificates "${missing[@]}"
    else
        error "Could not detect a supported package manager (apt, dnf, yum, pacman, zypper)."
        error "Please install manually: ${missing[*]}"
        exit 1
    fi

    success "Prerequisites installed."
}

fetch_to_file() {
    local url="$1"
    local dest="$2"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$dest"
    else
        wget -qO "$dest" "$url"
    fi
}

install_agy() {
    local binary_path="${TARGET_DIR}/agy"

    if [ -f "$binary_path" ]; then
        if [ "$FORCE_INSTALL" = true ]; then
            info "Removing existing binary at ${binary_path} (--force)..."
            if [ -w "$TARGET_DIR" ]; then
                rm -f "$binary_path"
            else
                run_as_root rm -f "$binary_path"
            fi
        else
            info "'agy' is already installed at ${binary_path}. Use --force to reinstall."
            return 0
        fi
    fi

    local tmp_script
    tmp_script="$(mktemp /tmp/agy-install.XXXXXX.sh)"
    trap 'rm -f "$tmp_script"' RETURN

    info "Downloading official Antigravity CLI installer..."
    fetch_to_file "$OFFICIAL_INSTALLER_URL" "$tmp_script"
    chmod +x "$tmp_script"

    info "Running official installer (target: ${TARGET_DIR})..."
    if [ "$USE_SYSTEM" = true ] || { [ -e "$TARGET_DIR" ] && [ ! -w "$TARGET_DIR" ]; }; then
        run_as_root bash "$tmp_script" --dir "$TARGET_DIR"
    else
        bash "$tmp_script" --dir "$TARGET_DIR"
    fi

    success "Antigravity CLI installed to ${binary_path}."
}

setup_gemini_symlink() {
    if [ "$CREATE_GEMINI_SYMLINK" = false ]; then
        return 0
    fi

    local agy_path="${TARGET_DIR}/agy"
    local gemini_path="${TARGET_DIR}/gemini"

    if [ ! -f "$agy_path" ]; then
        warn "Skipping 'gemini' symlink: ${agy_path} not found."
        return 0
    fi

    if [ -e "$gemini_path" ] && [ ! -L "$gemini_path" ] && [ "$FORCE_INSTALL" = false ]; then
        warn "${gemini_path} already exists and is not a symlink. Skipping (use --force to overwrite)."
        return 0
    fi

    if [ -w "$TARGET_DIR" ]; then
        ln -sf "$agy_path" "$gemini_path"
    else
        run_as_root ln -sf "$agy_path" "$gemini_path"
    fi

    success "Created symlink: ${gemini_path} -> ${agy_path}"
}

ensure_path() {
    if [ "$UPDATE_PATH" = false ] || [ "$USE_SYSTEM" = true ]; then
        return 0
    fi

    case ":${PATH}:" in
        *":${TARGET_DIR}:"*)
            return 0
            ;;
    esac

    local export_line="export PATH=\"${TARGET_DIR}:\$PATH\""
    local updated=false
    local rc_file

    for rc_file in "${HOME}/.bashrc" "${HOME}/.zshrc" "${HOME}/.profile"; do
        if [ -f "$rc_file" ]; then
            if ! grep -Fq "$TARGET_DIR" "$rc_file"; then
                {
                    echo ""
                    echo "# Added by Antigravity CLI (agy) installer"
                    echo "$export_line"
                } >> "$rc_file"
                info "Added ${TARGET_DIR} to PATH in ${rc_file}"
                updated=true
            fi
        fi
    done

    if [ "$updated" = false ] && [ ! -f "${HOME}/.bashrc" ] && [ ! -f "${HOME}/.zshrc" ]; then
        {
            echo ""
            echo "# Added by Antigravity CLI (agy) installer"
            echo "$export_line"
        } >> "${HOME}/.profile"
        info "Added ${TARGET_DIR} to PATH in ${HOME}/.profile"
    fi

    warn "Run 'export PATH=\"${TARGET_DIR}:\$PATH\"' or restart your shell to use agy/gemini in this session."
}

verify_installation() {
    local agy_path="${TARGET_DIR}/agy"
    if [ -x "$agy_path" ]; then
        local ver
        ver="$("$agy_path" --version 2>&1 || true)"
        success "Verification passed: ${ver}"
    else
        error "Installation verification failed: ${agy_path} is not executable."
        exit 1
    fi
}

show_interactive_menu() {
    local tty_in="/dev/stdin"
    if [ ! -t 0 ] && [ -r /dev/tty ]; then
        tty_in="/dev/tty"
    elif [ ! -t 0 ]; then
        error "Interactive menu requires a terminal (TTY)."
        exit 1
    fi

    echo ""
    echo -e "${BLUE}=== Installer Antigravity CLI (agy / gemini) - Linux ===${NC}"
    echo "Pilih mode instalasi:"
    echo "  1) Install User-level (~/.local/bin) - agy + gemini [Default]"
    echo "  2) Install System-wide (/usr/local/bin, sudo) - agy + gemini"
    echo "  3) Force Reinstall / Update (User-level)"
    echo "  4) Force Reinstall / Update (System-wide, sudo)"
    echo "  5) Install agy saja tanpa symlink gemini (User-level)"
    echo "  6) Install ke folder custom"
    echo "  0) Keluar"
    echo ""

    local choice
    printf "Masukkan pilihan [1-6, 0 untuk keluar]: "
    read -r choice < "$tty_in"

    case "$choice" in
        1|"")
            TARGET_DIR="${HOME}/.local/bin"
            USE_SYSTEM=false
            ;;
        2)
            USE_SYSTEM=true
            TARGET_DIR="/usr/local/bin"
            ;;
        3)
            TARGET_DIR="${HOME}/.local/bin"
            USE_SYSTEM=false
            FORCE_INSTALL=true
            ;;
        4)
            USE_SYSTEM=true
            TARGET_DIR="/usr/local/bin"
            FORCE_INSTALL=true
            ;;
        5)
            TARGET_DIR="${HOME}/.local/bin"
            USE_SYSTEM=false
            CREATE_GEMINI_SYMLINK=false
            ;;
        6)
            printf "Masukkan path folder tujuan: "
            read -r TARGET_DIR < "$tty_in"
            if [ -z "$TARGET_DIR" ]; then
                error "Path folder tidak boleh kosong."
                exit 1
            fi
            USE_SYSTEM=false
            ;;
        0)
            info "Instalasi dibatalkan."
            exit 0
            ;;
        *)
            error "Pilihan tidak valid: $choice"
            exit 1
            ;;
    esac
}

main() {
    if [ "$INTERACTIVE_MENU" = true ]; then
        show_interactive_menu
    fi
    check_environment
    install_dependencies
    install_agy
    setup_gemini_symlink
    ensure_path
    verify_installation

    echo ""
    success "All done! Run 'agy' or 'gemini' to get started."
}

main "$@"
