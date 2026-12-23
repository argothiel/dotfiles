#!/usr/bin/env bash
set -euo pipefail

[[ $EUID != 0 ]] || { echo 'Run user configuration installation as your regular user.' >&2; exit 1; }
backup=false
case "${1:-}" in
  --backup) backup=true ;;
  '') ;;
  *) echo 'Usage: ./install-links.sh [--backup]' >&2; exit 1 ;;
esac
[[ $# -le 1 ]] || { echo 'Unexpected arguments.' >&2; exit 1; }

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
target_dir=${DOTFILES_TARGET:-$HOME}
for dir in "$target_dir" "$target_dir/.config"; do
  if [[ ( -e $dir || -L $dir ) && ! -d $dir ]]; then
    echo "Expected a directory: $dir" >&2
    exit 1
  fi
done
files=(.bashrc .shrc .sh_paths .sh_aliases .gitconfig .tmux.conf .config/fish .config/nvim)
sources=(.bashrc .shrc .sh_paths .sh_aliases home/.gitconfig home/.tmux.conf home/.config/fish home/.config/nvim)
conflicts=()

for i in "${!files[@]}"; do
  dest=$target_dir/${files[i]}
  source=$repo_dir/${sources[i]}
  if [[ -e $dest || -L $dest ]]; then
    if [[ -L $dest && $(readlink -f -- "$dest") == "$source" ]]; then
      continue
    fi
    conflicts+=("${files[i]}")
  fi
done

if ((${#conflicts[@]})); then
  if [[ $backup != true ]]; then
    printf 'Existing file or directory: %s\n' "${conflicts[@]}" >&2
    echo 'No links changed. Review the conflicts, then use --backup to preserve and replace them.' >&2
    exit 1
  fi
  backup_root=$target_dir/.local/state/dotfiles/backups
  mkdir -p -- "$backup_root"
  backup_dir=$(mktemp -d "$backup_root/$(date +%Y%m%d-%H%M%S).XXXXXX")
  for file in "${conflicts[@]}"; do
    mkdir -p -- "$backup_dir/$(dirname -- "$file")"
    mv -- "$target_dir/$file" "$backup_dir/$file"
  done
  echo "Previous configuration saved in $backup_dir"
fi

for i in "${!files[@]}"; do
  dest=$target_dir/${files[i]}
  [[ -L $dest ]] && continue
  mkdir -p -- "$(dirname -- "$dest")"
  ln -s -- "$repo_dir/${sources[i]}" "$dest"
done
echo 'Configuration links are ready.'
