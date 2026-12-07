#!/bin/bash
# Clean Linux System — Desktop Installer
# Creates a .desktop entry to run clean-linux-system.sh with sudo

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_SCRIPT="${SCRIPT_DIR}/clean-linux-system.sh"

if [[ ! -f "$TARGET_SCRIPT" ]]; then
    echo "Error: clean-linux-system.sh not found in $SCRIPT_DIR"
    exit 1
fi

DESKTOP_DIR="${HOME}/.local/share/applications"
mkdir -p "$DESKTOP_DIR"

ICON_DIR="${HOME}/.local/share/icons/hicolor/scalable/apps"
mkdir -p "$ICON_DIR"

cp "${SCRIPT_DIR}/broom.svg" "${ICON_DIR}/clean-linux-system.svg"

DESKTOP_FILE="${DESKTOP_DIR}/clean-linux-system.desktop"

cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=Clean Linux System
Comment=Root-level system cleanup for Debian/Ubuntu
Exec=pkexec env DISPLAY=\$DISPLAY XAUTHORITY=\$XAUTHORITY "${TARGET_SCRIPT}"
Icon=clean-linux-system
Terminal=true
Categories=System;Settings;
Keywords=clean;cleanup;apt;cache;system;
StartupNotify=true
EOF

chmod +x "$DESKTOP_FILE"

# Update icon cache if available
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q "${HOME}/.local/share/icons/hicolor" 2>/dev/null || true

echo "Desktop entry created at: $DESKTOP_FILE"
echo "Icon installed to: ${ICON_DIR}/clean-linux-system.svg"
echo "You can now launch 'Clean Linux System' from your application menu."
echo "It will prompt for your password via pkexec (sudo GUI)."