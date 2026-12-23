#!/usr/bin/env bash
set -euo pipefail

[[ $EUID == 0 ]] || { echo 'Run this script from a root shell.' >&2; exit 1; }

# Preserve existing installations, including locally built development versions.
if command -v nvim >/dev/null 2>&1; then
  echo "Keeping existing Neovim: $(command -v nvim)"
  exit 0
fi

case "$(uname -m)" in
  x86_64) arch=x86_64 ;;
  aarch64|arm64) arch=arm64 ;;
  *) echo 'Unsupported Neovim architecture.' >&2; exit 1 ;;
esac

download_dir=$(mktemp -d)
trap 'rm -rf -- "$download_dir"' EXIT
cd -- "$download_dir"
curl --fail --silent --show-error --location \
  "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$arch.appimage" \
  -o nvim.appimage
chmod +x nvim.appimage
# Validate the image and its runtime before installing; extraction needs no FUSE.
./nvim.appimage --appimage-extract >/dev/null
./squashfs-root/AppRun --version
install -m 755 nvim.appimage /usr/local/bin/nvim
