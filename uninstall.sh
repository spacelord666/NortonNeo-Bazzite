#!/bin/bash
#
# Norton Neo AI Browser Uninstaller for Bazzite/Fedora
#
set -euo pipefail

# ── Configuration ──────────────────────────────────────────────────
DEFAULT_INSTALL_DIR="${HOME}/Applications/NortonNeo"
INSTALL_DIR="${DEFAULT_INSTALL_DIR}"

# ── Colour / helpers ─────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { printf "${GREEN}[INFO]${NC}  %s\n" "$1"; }
warn()  { printf "${YELLOW}[WARN]${NC}  %s\n" "$1"; }
error() { printf "${RED}[ERROR]${NC} %s\n" "$1" >&2; }

version() {
    echo "Norton Neo Uninstaller for Bazzite/Fedora  v1.0"
    echo ""
    echo "Usage: ./uninstall.sh [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -d, --dir DIR       Installation directory (default: ~/Applications/NortonNeo)"
    echo "  -h, --help          Print this help and exit"
}

# ── Argument parsing ─────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
    case "$1" in
        -d|--dir)
            INSTALL_DIR="$2"
            shift 2
            ;;
        -h|--help)
            version
            exit 0
            ;;
        *)
            error "Unknown option: $1"
            version
            exit 1
            ;;
    esac
done

LAUNCHER="${HOME}/.local/bin/norton-neo"
DESKTOP_FILE="${HOME}/.local/share/applications/norton-neo.desktop"

info "Removing Norton Neo AI Browser..."

if [ "${1:-}" != "-y" ]; then
    read -p "Are you sure you want to uninstall Neo Browser? [y/N] " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        warn "Uninstall cancelled."
        exit 0
    fi
fi

# Remove launcher
if [ -f "$LAUNCHER" ]; then
    rm "$LAUNCHER"
    info "Removed launcher: $LAUNCHER"
fi

# Remove desktop entry
if [ -f "$DESKTOP_FILE" ]; then
    rm "$DESKTOP_FILE"
    info "Removed desktop entry: $DESKTOP_FILE"
fi

# Remove installation directory
if [ -d "$INSTALL_DIR" ]; then
    rm -rf "$INSTALL_DIR"
    info "Removed installation directory: $INSTALL_DIR"
fi

info "Uninstall complete."
