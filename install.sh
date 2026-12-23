#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

case "${1:-}" in
  --system)
    [[ $# == 1 ]] || { echo 'Unexpected arguments.' >&2; exit 1; }
    [[ $EUID == 0 ]] || { echo 'Run --system from a root shell.' >&2; exit 1; }
    . /etc/os-release
    case "$ID" in
      ubuntu) ./install-ubuntu.sh ;;
      *) echo "Unsupported distribution: $ID" >&2; exit 1 ;;
    esac
    ./install-common-root.sh
    ;;
  --plugins)
    [[ $# == 1 ]] || { echo 'Unexpected arguments.' >&2; exit 1; }
    ./install-plugins.sh
    ;;
  --links)
    shift
    ./install-links.sh "$@"
    ;;
  -h|--help)
    echo 'Usage: ./install.sh [--backup | --links [--backup] | --plugins | --system]'
    echo 'Default: link user configuration and install missing plugins.'
    echo '--backup moves conflicting files to ~/.local/state/dotfiles/backups first.'
    echo '--system installs Ubuntu packages and a missing Neovim; requires root.'
    ;;
  ''|--backup)
    ./install-links.sh "$@"
    ./install-plugins.sh
    ;;
  *) echo "Unknown option: $1" >&2; exit 1 ;;
esac
