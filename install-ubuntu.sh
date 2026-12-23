#!/usr/bin/env bash
set -euo pipefail

[[ $EUID == 0 ]] || { echo 'Run this script from a root shell.' >&2; exit 1; }

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get -y install bash bat colortest curl fish fzf git git-delta grep jq libfuse2 lsd nfs-common podman putty-tools python-is-python3 python3-pip rclone ripgrep tmux tzdata wget xsel \
  clang clangd g++ gdb cmake \
  golang-go ruby nodejs npm luarocks cargo composer php openjdk-21-jdk-headless \
  apt-transport-https ca-certificates gnupg fd-find tree-sitter-cli \
  python3-jenkinsapi python3-venv

download_dir=$(mktemp -d)
trap 'rm -rf -- "$download_dir"' EXIT
curl --fail --silent --show-error --location https://packages.cloud.google.com/apt/doc/apt-key.gpg -o "$download_dir/cloud.asc"
gpg --batch --yes --dearmor -o "$download_dir/cloud.gpg" "$download_dir/cloud.asc"
install -m 644 "$download_dir/cloud.gpg" /usr/share/keyrings/cloud.google.gpg
printf '%s\n' 'deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main' > /etc/apt/sources.list.d/google-cloud-sdk.list

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get -y install google-cloud-cli

npm install -g neovim

echo 'System packages installed. Run install.sh as your regular user next.'
