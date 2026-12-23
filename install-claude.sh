#!/usr/bin/env bash
#
# Automated installer for Claude Code CLI (claude) on Linux.
# Supports Debian/Ubuntu (apt), Fedora/RHEL/Rocky/Alma (dnf/yum),
# Arch/Manjaro (pacman), openSUSE (zypper), and other Linux distros.
#

set -euo pipefail

OFFICIAL_INSTALLER_URL="https://claude.ai/install.sh"
TARGET_CHANNEL="stable"
FORCE_INSTALL=false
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
Automated installer for Claude Code CLI (claude) on Linux.

Usage: $(basename "$0") [options]

Options:
  -c, --channel <val>  Release channel or version: stable, latest, or X.Y.Z (default: stable)
  -f, --force          Reinstall/update even if claude is already installed
      --no-path        Do not modify shell rc files (~/.bashrc, ~/.zshrc, ~/.profile)
  -m, --menu           Launch interactive menu to choose installation mode
  -h, --help           Show this help message

Examples:
  ./$(basename "$0")
  ./$(basename "$0") --channel latest --force
  ./$(basename "$0") --menu
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        -c|--channel)
            if [ -z "${2:-}" ]; then
                error "Missing value for $1"
                exit 1
            fi
            TARGET_CHANNEL="$2"
            shift 2
            ;;
        -f|--force)
            FORCE_INSTALL=true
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

    success "Compatible Linux environment detected ($arch)."
}

install_dependencies() {
    local missing=()

    if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
        missing+=("curl")
    fi
    if ! command -v tar >/dev/null 2>&1; then
        missing+=("tar")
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

install_claude() {
    local local_bin="${HOME}/.local/bin/claude"
    local existing_bin=""
    existing_bin="$(command -v claude || true)"
    if [ -z "$existing_bin" ] && [ -x "$local_bin" ]; then
        existing_bin="$local_bin"
    fi

    if [ -n "$existing_bin" ] && [ "$FORCE_INSTALL" = false ]; then
        info "'claude' is already installed at ${existing_bin}. Use --force to reinstall/update."
        return 0
    fi

    local tmp_script
    tmp_script="$(mktemp /tmp/claude-install.XXXXXX.sh)"
    trap 'rm -f "$tmp_script"' RETURN

    info "Downloading official Claude Code CLI installer..."
    fetch_to_file "$OFFICIAL_INSTALLER_URL" "$tmp_script"
    chmod +x "$tmp_script"

    info "Running official installer (channel: ${TARGET_CHANNEL})..."
    bash "$tmp_script" "$TARGET_CHANNEL"

    success "Claude Code CLI installed."
}

ensure_path() {
    if [ "$UPDATE_PATH" = false ]; then
        return 0
    fi

    local target_dir="${HOME}/.local/bin"
    if [ ! -d "$target_dir" ]; then
        return 0
    fi

    case ":${PATH}:" in
        *":${target_dir}:"*)
            return 0
            ;;
    esac

    local export_line="export PATH=\"${target_dir}:\$PATH\""
    local updated=false
    local rc_file

    for rc_file in "${HOME}/.bashrc" "${HOME}/.zshrc" "${HOME}/.profile"; do
        if [ -f "$rc_file" ]; then
            if ! grep -Fq "$target_dir" "$rc_file"; then
                {
                    echo ""
                    echo "# Added by Claude Code CLI installer"
                    echo "$export_line"
                } >> "$rc_file"
                info "Added ${target_dir} to PATH in ${rc_file}"
                updated=true
            fi
        fi
    done

    if [ "$updated" = false ] && [ ! -f "${HOME}/.bashrc" ] && [ ! -f "${HOME}/.zshrc" ]; then
        {
            echo ""
            echo "# Added by Claude Code CLI installer"
            echo "$export_line"
        } >> "${HOME}/.profile"
        info "Added ${target_dir} to PATH in ${HOME}/.profile"
    fi

    warn "Run 'export PATH=\"${target_dir}:\$PATH\"' or restart your shell to use claude in this session."
}

verify_installation() {
    local claude_bin=""
    claude_bin="$(command -v claude || true)"
    if [ -z "$claude_bin" ] && [ -x "${HOME}/.local/bin/claude" ]; then
        claude_bin="${HOME}/.local/bin/claude"
    fi

    if [ -n "$claude_bin" ] && [ -x "$claude_bin" ]; then
        local ver
        ver="$("$claude_bin" --version 2>&1 || true)"
        success "Verification passed: ${ver}"
    else
        error "Installation verification failed: claude binary not found or not executable."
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
    echo -e "${BLUE}=== Installer Claude Code CLI (claude) - Linux ===${NC}"
    echo "Pilih mode instalasi:"
    echo "  1) Install Stable [Default]"
    echo "  2) Install Latest"
    echo "  3) Force Reinstall / Update (Stable)"
    echo "  4) Force Reinstall / Update (Latest)"
    echo "  5) Install versi spesifik (contoh: 2.1.0)"
    echo "  0) Keluar"
    echo ""

    local choice
    printf "Masukkan pilihan [1-5, 0 untuk keluar]: "
    read -r choice < "$tty_in"

    case "$choice" in
        1|"")
            TARGET_CHANNEL="stable"
            ;;
        2)
            TARGET_CHANNEL="latest"
            ;;
        3)
            TARGET_CHANNEL="stable"
            FORCE_INSTALL=true
            ;;
        4)
            TARGET_CHANNEL="latest"
            FORCE_INSTALL=true
            ;;
        5)
            printf "Masukkan versi target: "
            read -r TARGET_CHANNEL < "$tty_in"
            if [ -z "$TARGET_CHANNEL" ]; then
                error "Versi tidak boleh kosong."
                exit 1
            fi
            FORCE_INSTALL=true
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
    install_claude
    ensure_path
    verify_installation

    echo ""
    success "All done! Run 'claude' in your project directory to get started."
}

main "$@"
