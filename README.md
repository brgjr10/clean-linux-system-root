# 🧹 Clean Linux System — Root Edition

> **Cleaner tools for Linux Debian**
> Optimized for root-level system maintenance.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/platform-Debian%20%7C%20Ubuntu-blue)](https://www.debian.org/)
[![Shell](https://img.shields.io/badge/shell-bash-89e051)](https://www.gnu.org/software/bash/)

---

## ✨ Features

- 📋 **Clean journal logs** — Vacuum logs older than 5 days, limit journal size to 1G
- 🗂️ **Clean APT cache** — Free up space used by downloaded package files (`apt-get clean`, `autoclean`, `autoremove --purge`)
- 🗑️ **Remove old config files** — Purge leftover configs from uninstalled packages
- 🐧 **Remove old kernels** — Keep only the kernels you need (via `apt-get autoremove --purge`)
- 🪣 **Empty user trash** — Wipe `~/.local/share/Trash` for the target user
- 🌐 **Wipe browser caches** — Deletes cache directories for Chrome, Firefox, and Chromium (bookmarks, passwords, and profiles are **preserved**)
- 📦 **Remove Node.js caches** — Clears npm cache and removes `~/.npm` directories
- 🐹 **Clean Go caches** — Removes Go module cache (`go clean -modcache`), `pkg/mod`, and build cache
- 🐍 **Clean Python bytecode** — Removes `__pycache__` folders system-wide
- 🐍 **Purge pip cache** — Clears pip3 cache for user and root
- ⚡ **Purge cache & temp directories** — Removes stale files from `~/.cache` (older than 7 days), thumbnails, `/tmp` (older than 1 day), and `/var/tmp` (older than 3 days)
- 🔒 **Reset APT locks safely** — Removes APT/dpkg lock files only when not in use (checked via `fuser`)
- 📝 **Clean old log files** — Removes `.gz` and `.old` rotated logs in `/var/log`

> ⚠️ **This is the Root Version** — Run from the root terminal.

---

## 🚀 Getting Started

Open a **root terminal** and run the following commands:

```bash
# Clone the repository
git clone https://github.com/brgjr10/clean-linux-system-root.git

# Navigate into the directory
cd clean-linux-system-root

# Make the script executable
chmod +x *
```

---

## ▶️ Usage

### 🔍 Safe Mode (no deletion)
Preview what will be cleaned without making any changes:

```bash
./clean-linux-system.sh --dry-run
```

### 🧹 Real Cleanup
Run the full cleanup:

```bash
./clean-linux-system.sh
```

---

## 🏠 Home User Version

Looking for a non-root version for everyday home use?

👉 **[clean-linux-system](https://github.com/spyschools/clean-linux-system/)** — Tools for home Linux users

---

## 📋 Requirements

- Debian-based Linux distribution (Debian, Ubuntu, Linux Mint, etc.)
- Root or sudo access
- Bash shell

---

## ⚠️ Disclaimer

Always run `--dry-run` first to review what will be removed before performing the actual cleanup. Use at your own risk.

---

## 👥 Authors & Editors

- **fariz azhari** (spyschools) — Original author
- **brgjr10** — Editor

## 📄 License

This project is open source. Contributions and feedback are welcome!
"spy schools / fariz azhari"