#!/bin/bash
#
# Norton Neo AI Browser Updater for Bazzite/Fedora
# Re-installs the latest version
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

version() {
    echo "Norton Neo Updater for Bazzite/Fedora  v1.0"
    echo ""
    echo "Usage: ./update.sh [OPTIONS]"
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
            echo "Unknown option: $1" >&2
            version
            exit 1
            ;;
    esac
done

warn "This will update Neo Browser in: $INSTALL_DIR"
read -p "Continue? [y/N] " -n 1 -r
echo

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    warn "Update cancelled."
    exit 0
fi

# Run install script with force flag
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SCRIPT_DIR/install.sh" -d "$INSTALL_DIR" -f
