#!/bin/bash
#
# Norton Neo AI Browser Installer for Bazzite/Fedora
# Standalone portable installation (no root required)
#
set -euo pipefail

# ── Configuration ──────────────────────────────────────────────────
NEO_URL="https://download.neobrowser.ai/installer/linux/x64"
NEO_DEB="neo-browser-linux.deb"
TMP_DIR="$(mktemp -d -t neo-install.XXXXXXXXXX)"

# Default install location (local)
DEFAULT_INSTALL_DIR="${HOME}/Applications/NortonNeo"
INSTALL_DIR="${DEFAULT_INSTALL_DIR}"

# ── Colour / helpers ─────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Colour

info()  { printf "${GREEN}[INFO]${NC}  %s\n" "$1"; }
warn()  { printf "${YELLOW}[WARN]${NC}  %s\n" "$1"; }
error() { printf "${RED}[ERROR]${NC} %s\n" "$1" >&2; }

cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

version() {
    echo "Norton Neo Installer for Bazzite/Fedora  v1.0"
    echo ""
    echo "Usage: ./install.sh [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -d, --dir DIR       Target installation directory (default: ~/Applications/NortonNeo)"
    echo "  -f, --force         Overwrite an existing installation"
    echo "  -h, --help          Print this help and exit"
    echo ""
    echo "Examples:"
    echo "  ./install.sh                                              # install locally"
    echo "  ./install.sh -d /media/myusb/Applications/NortonNeo       # install to external drive"
}

# ── Argument parsing ─────────────────────────────────────────────────
FORCE=false
while [[ $# -gt 0 ]]; do
    case "$1" in
        -d|--dir)
            INSTALL_DIR="$2"
            shift 2
            ;;
        -f|--force)
            FORCE=true
            shift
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

# Convert to absolute path
if [[ ! "${INSTALL_DIR}" = /* ]]; then
    INSTALL_DIR="${PWD}/${INSTALL_DIR}"
fi

info "Target directory: $INSTALL_DIR"

# ── Dependency checks ────────────────────────────────────────────────
info "Checking dependencies..."
for cmd in curl ar tar; do
    if ! command -v "$cmd" &>/dev/null; then
        error "$cmd is required but not found."
        echo "Please install it: sudo rpm-ostree install $cmd"
        exit 1
    fi
done

# ── Existing installation check ──────────────────────────────────────
if [ -d "$INSTALL_DIR" ] && [ "$FORCE" = false ]; then
    warn "Installation found at: $INSTALL_DIR"
    warn "Use -f to overwrite or specify a different directory with -d"
    exit 1
fi

# ── Download ─────────────────────────────────────────────────────────
info "Downloading Norton Neo AI Browser..."
if ! curl -L --progress-bar -o "$TMP_DIR/$NEO_DEB" "$NEO_URL"; then
    error "Download failed. Please check your internet connection."
    exit 1
fi
info "Download complete."

# ── Extract ───────────────────────────────────────────────────────────
info "Extracting package..."
mkdir -p "$TMP_DIR/extract"
cd "$TMP_DIR/extract"
ar x "$TMP_DIR/$NEO_DEB"

# The data archive contains opt/ usr/ etc/ – extract it all to the target
mkdir -p "$INSTALL_DIR"
tar -xf data.tar.xz -C "$INSTALL_DIR"

# Check expected binary exists
CHROME_BINARY="$INSTALL_DIR/opt/neo/neo/chrome"
if [ ! -f "$CHROME_BINARY" ]; then
    error "Extraction failed: chrome binary not found at expected path"
    exit 1
fi

info "Extracted to $INSTALL_DIR"

# ── Launcher & desktop entry ───────────────────────────────────────
LOCAL_BIN="${HOME}/.local/bin"
LOCAL_APPS="${HOME}/.local/share/applications"
mkdir -p "$LOCAL_BIN" "$LOCAL_APPS"

# Write launcher
LAUNCHER="$LOCAL_BIN/norton-neo"
cat > "$LAUNCHER" <<LAUNCHER_EOF
#!/bin/bash
# Auto-generated launcher for Norton Neo AI Browser
NEO_DIR="$INSTALL_DIR/opt/neo/neo"

if [ ! -d "\$NEO_DIR" ]; then
    echo "Error: Norton Neo installation not found at \$NEO_DIR" >&2
    echo "Please verify the external drive is mounted or reinstall." >&2
    exit 1
fi

exec "\$NEO_DIR/neo-browser" "\$@"
LAUNCHER_EOF
chmod +x "$LAUNCHER"

# Choose icon size
ICON_PATH="$INSTALL_DIR/opt/neo/neo/product_logo_256.png"
[ -f "$ICON_PATH" ] || ICON_PATH="$INSTALL_DIR/opt/neo/neo/product_logo_128.png"

# Write desktop entry
DESKTOP_FILE="$LOCAL_APPS/norton-neo.desktop"
cat > "$DESKTOP_FILE" <<DESKTOP_EOF
[Desktop Entry]
Name=Neo Browser
GenericName=Web Browser
Comment=Browse the World Wide Web with AI assistance
Exec=${LAUNCHER} %U
Icon=${ICON_PATH}
Type=Application
Categories=Network;WebBrowser;
MimeType=text/html;text/xml;application/xhtml+xml;x-scheme-handler/http;x-scheme-handler/https;
StartupNotify=true
Actions=new-window;new-private-window;

[Desktop Action new-window]
Name=New Window
Exec=${LAUNCHER} %U

[Desktop Action new-private-window]
Name=New Incognito Window
Exec=${LAUNCHER} --incognito %U
DESKTOP_EOF
chmod +x "$DESKTOP_FILE"

# ── Summary ──────────────────────────────────────────────────────────
info "Installation complete!"
echo ""
echo "  Binary:      $LAUNCHER"
echo "  Desktop:     $DESKTOP_FILE"
echo "  Install dir: $INSTALL_DIR"
echo ""
echo "  Launch from terminal:  norton-neo"
echo "  Launch from menu:      Neo Browser"
echo ""

if [ "$INSTALL_DIR" != "$DEFAULT_INSTALL_DIR" ]; then
    echo "  Note: This is a portable installation on an external/secondary path."
    echo "        Ensure the drive is always mounted before launching Neo Browser."
fi
