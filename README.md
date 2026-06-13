# Norton Neo AI Browser for Bazzite/Fedora

Stand-alone portable installation of **Norton Neo AI Browser** for immutable Fedora distributions (e.g., Bazzite, Fedora Silverblue/Kinoite). No root access or `rpm-ostree` required.

## What is this?

This repository contains scripts to download, extract, and install the [Norton Neo AI Browser](https://neobrowser.ai) (`.deb` package) on any Fedora-based system without touching the immutable base OS.

## Prerequisites

- Fedora/Bazzite (or any Fedora-based distribution)
- `curl`, `ar`, and `tar` installed (usually present by default)
- External drive (optional, for portable installation)

## Quick Start

```bash
# 1. Clone or download this repo
git clone https://github.com/YOUR_USERNAME/NortonNeo-Bazzite.git

# 2. Change into the directory
cd NortonNeo-Bazzite

# 3. Run the installer
./install.sh
```

To install to an **external drive** (e.g. `/media/myusb/Applications/NortonNeo`):

```bash
./install.sh -d /media/myusb/Applications/NortonNeo
```

## Installation Details

The installer performs the following:

1. Downloads the latest `.deb` from https://download.neobrowser.ai
2. Extracts the contents to the specified directory
3. Creates a launcher script in `~/.local/bin/norton-neo`
4. Creates a desktop entry at `~/.local/share/applications/norton-neo.desktop`

This means no system files are modified, and the browser works entirely in user space.

## Usage

### Launch from terminal

```bash
norton-neo
```

### Launch from desktop

The application will appear in your application menu as **"Neo Browser"**.

## Uninstalling

```bash
./uninstall.sh
```

To remove from a custom directory:

```bash
./uninstall.sh -d /path/to/your/install/dir
```

## Updating

The update script re-downloads and re-installs the latest version:

```bash
./update.sh
```

## Important Notes for External Drive Users

- Ensure your external drive is mounted before launching the browser.
- If the drive is unmounted, the launcher will display a helpful error message.
- External drives mounted with `nosuid` won't affect this browser, as modern Fedora uses user namespaces for the Chrome sandbox by default.

## Troubleshooting

### Dependencies Missing

If `curl`, `ar`, or `tar` are missing, install them:

```bash
rpm-ostree install binutils curl
```

### Desktop Entry Not Appearing

Log out and log back in, or run:

```bash
update-desktop-database ~/.local/share/applications/
```

### Browser Doesn't Start

Check if all required libraries are present:

```bash
ldd ~/Applications/NortonNeo/opt/neo/neo/chrome | grep "not found"
```

## License

These scripts are provided as-is for convenience. Norton Neo is a product of Gen Digital / Norton. This repository is an unofficial installer.
