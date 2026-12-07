#!/bin/bash
# ==============================================================
#  Script Name : Clean Linux System
#  File Name   : clean-linux-system.sh
#  Author      : Spy Schools / Fariz Azhari (Fixed by Brodie Grant)
#  Description : Cleans logs, package caches, dev caches, browser
#                caches, and temp files safely on Linux.
# ==============================================================

# Ensure script is run with sudo/root
if [[ $EUID -ne 0 ]]; then
    echo "Please run this script with sudo: sudo $0"
    exit 1
fi

# Resolve the actual non-root user's home directory
REAL_USER="${SUDO_USER:-$USER}"
USER_HOME=$(getent passwd "$REAL_USER" | cut -d: -f6)
ROOT_HOME="/root"
step() { echo -e "\n[$1] $2"; }

echo "=============================================="
echo "  Clean Linux System (Safe & Fixed)"
echo "  Target User: $REAL_USER ($USER_HOME)"
echo "=============================================="
echo "This script cleans logs, apt/dev caches, browser caches, and tmp."
echo "Browser bookmarks, passwords, and profiles will NOT be deleted."
read -rp "Continue? (y/N): " answer
[[ "$answer" =~ ^[Yy]$ ]] || { echo "Cancelled."; exit 0; }

step 1 "Remove journal logs older than 5 days"
journalctl --vacuum-time=5d

step 2 "Limit journal size to 1G"
journalctl --vacuum-size=1G

step 3 "Check running apt processes"
ps aux | grep '[a]pt'
if pgrep -x "apt|apt-get|dpkg|unattended-upgr" >/dev/null 2>&1; then
    echo "!! apt/dpkg processes are still running. Continuing may corrupt packages."
    read -rp "Continue anyway? (y/N): " proceed
    [[ "$proceed" =~ ^[Yy]$ ]] || exit 1
fi

step 4 "Remove pkgcache.bin"
rm -f /var/cache/apt/pkgcache.bin

step 5 "Remove srcpkgcache.bin"
rm -f /var/cache/apt/srcpkgcache.bin

step 6 "Check apt lists lock (safe skip if idle)"
if ! fuser /var/lib/apt/lists/lock >/dev/null 2>&1; then
    rm -f /var/lib/apt/lists/lock
fi

step 7 "Check apt archives lock (safe skip if idle)"
if ! fuser /var/cache/apt/archives/lock >/dev/null 2>&1; then
    rm -f /var/cache/apt/archives/lock
fi

step 8 "Check dpkg lock-frontend (safe skip if idle)"
if ! fuser /var/lib/dpkg/lock-frontend >/dev/null 2>&1; then
    rm -f /var/lib/dpkg/lock-frontend
fi

step 9 "Check dpkg lock (safe skip if idle)"
if ! fuser /var/lib/dpkg/lock >/dev/null 2>&1; then
    rm -f /var/lib/dpkg/lock
fi

step 10 "Clean stale apt package lists"
apt-get clean

step 11 "Reconfigure pending dpkg packages"
dpkg --configure -a

step 12 "Clean Go module cache"
if command -v go >/dev/null 2>&1; then
    sudo -u "$REAL_USER" go clean -modcache 2>/dev/null || true
    go clean -modcache 2>/dev/null || true
else
    echo "Go is not installed, skipped."
fi

step 13 "Remove Go pkg/mod"
rm -rf "$ROOT_HOME/go/pkg/mod" "$USER_HOME/go/pkg/mod"

step 14 "Remove Go build cache"
rm -rf "$ROOT_HOME/.cache/go-build" "$USER_HOME/.cache/go-build"

step 15 "Remove npm cache"
if command -v npm >/dev/null 2>&1; then
    sudo -u "$REAL_USER" npm cache clean --force 2>/dev/null || true
fi
rm -rf "$ROOT_HOME/.npm" "$USER_HOME/.npm"

step 16 "Remove __pycache__ in home"
if [ -d "$USER_HOME" ]; then
    find "$USER_HOME" -xdev -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null
fi

step 17 "Remove __pycache__ system-wide (fast, root filesystem only)"
find / -xdev \( -path /proc -o -path /sys -o -path /dev -o -path /run -o -path /var/lib/docker -o -path /usr/lib \) -prune -o -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null

step 18 "Purge pip cache"
if command -v pip3 >/dev/null 2>&1; then
    sudo -u "$REAL_USER" pip3 cache purge 2>/dev/null || true
    pip3 cache purge 2>/dev/null || true
else
    echo "pip3 is not installed, skipped."
fi

step 19 "Remove Google Chrome cache (keeping profile & passwords)"
rm -rf "$USER_HOME/.cache/google-chrome/"*

step 20 "Remove Firefox cache (keeping profile & passwords)"
rm -rf "$USER_HOME/.cache/mozilla/firefox/"*

step 21 "Remove Chromium cache (keeping profile & passwords)"
rm -rf "$USER_HOME/.cache/chromium/"*

step 22 "Empty Trash"
rm -rf "$USER_HOME/.local/share/Trash/"*

step 23 "Remove stale ~/.cache files (older than 7 days)"
if [ -d "$USER_HOME/.cache" ]; then
    find "$USER_HOME/.cache" -mindepth 1 -mtime +7 -delete 2>/dev/null
fi

step 24 "Remove thumbnails"
rm -rf "$USER_HOME/.cache/thumbnails/"*

step 25 "Safely clean /tmp contents (preserving active sockets)"
systemd-tmpfiles --clean
find /tmp -mindepth 1 -maxdepth 1 ! -name ".*" ! -type s -mtime +1 -exec rm -rf {} + 2>/dev/null

step 26 "Safely clean /var/tmp contents"
find /var/tmp -mindepth 1 -maxdepth 1 ! -type s -mtime +3 -exec rm -rf {} + 2>/dev/null

step 27 "Remove old logs (.gz and .old)"
rm -f /var/log/*.gz /var/log/*.old

step 28 "Clean apt packages"
apt-get autoremove --purge -y
apt-get autoclean -y
apt-get clean -y

echo -e "\nDone. System cleanup completed."

