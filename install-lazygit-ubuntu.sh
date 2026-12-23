#!/usr/bin/env bash
set -euo pipefail

case "$(uname -m)" in
  x86_64) arch=x86_64 ;;
  aarch64|arm64) arch=arm64 ;;
  *) echo 'Unsupported lazygit architecture.' >&2; exit 1 ;;
esac

download_dir=$(mktemp -d)
trap 'rm -rf -- "$download_dir"' EXIT
curl --fail --silent --show-error --location \
  https://api.github.com/repos/jesseduffield/lazygit/releases/latest -o "$download_dir/release.json"
asset_url=$(jq -er --arg suffix "_linux_$arch.tar.gz" \
  '[.assets[] | select(.name | ascii_downcase | endswith($suffix)) | .browser_download_url] | if length == 1 then .[0] else error("Expected one lazygit archive") end' \
  "$download_dir/release.json")
curl --fail --silent --show-error --location "$asset_url" -o "$download_dir/lazygit.tar.gz"
tar -xzf "$download_dir/lazygit.tar.gz" -C "$download_dir" lazygit
"$download_dir/lazygit" --version
install -d "$HOME/bin"
install -m 755 "$download_dir/lazygit" "$HOME/bin/lazygit"
