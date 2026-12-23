#!/usr/bin/env bash
set -euo pipefail

[[ $EUID != 0 ]] || { echo 'Install user plugins as your regular user.' >&2; exit 1; }
repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
fish_config=${XDG_CONFIG_HOME:-$HOME/.config}/fish
[[ -f $fish_config/fish_plugins ]] || { echo 'Link the Fish configuration before installing plugins.' >&2; exit 1; }
for cmd in curl fish git; do
  command -v "$cmd" >/dev/null || { echo "Missing dependency: $cmd" >&2; exit 1; }
done

download_dir=$(mktemp -d)
cp -- "$fish_config/fish_plugins" "$download_dir/fish_plugins"
cleanup() {
  # Fisher rewrites its manifest even after a partial download failure. Keep the
  # declared plugin list so the next run can retry every requested plugin.
  cp -- "$download_dir/fish_plugins" "$fish_config/fish_plugins"
  rm -rf -- "$download_dir"
}
trap cleanup EXIT
curl --fail --silent --show-error --location \
  https://raw.githubusercontent.com/jorgebucaran/fisher/4.4.8/functions/fisher.fish \
  -o "$download_dir/fisher.fish"

# Fisher can report success after a failed download, so check its file inventory.
# Restore only missing/incomplete plugins; leave complete installations untouched.
TMPDIR=$download_dir fish -c '
  source $argv[1]; or exit 1
  set -l plugins (string match --regex -- "^[^\\s]+\$" < $__fish_config_dir/fish_plugins)
  for plugin in $plugins
    set -l files_var _fisher_(string escape --style=var -- $plugin)_files
    set -l missing 0
    set -q $files_var; or set missing 1
    for file in $$files_var
      test -f (string replace -- "~" "$HOME" "$file"); or set missing 1
    end
    if test $missing = 1
      fisher install $plugin; or exit 1
    end
    contains -- $plugin $_fisher_plugins; or exit 1
    set -q $files_var; or exit 1
    for file in $$files_var
      test -f (string replace -- "~" "$HOME" "$file"); or exit 1
    end
  end
' "$download_dir/fisher.fish"

mkdir -p "$HOME/.tmux/plugins"
plugin_pattern="^set[[:space:]]+-g[[:space:]]+@plugin[[:space:]]+'([[:alnum:]_.-]+/[[:alnum:]_.-]+)'[[:space:]]*$"
while IFS= read -r line; do
  if [[ $line =~ $plugin_pattern ]]; then
    plugin=${BASH_REMATCH[1]}
    dest=$HOME/.tmux/plugins/${plugin##*/}
    if [[ -d $dest/.git ]]; then
      continue
    fi
    [[ ! -e $dest && ! -L $dest ]] || { echo "Plugin path already exists: $dest" >&2; exit 1; }
    git -c core.sshCommand='ssh -o BatchMode=yes' clone --depth 1 "https://github.com/$plugin.git" "$download_dir/${plugin##*/}"
    mv -- "$download_dir/${plugin##*/}" "$dest"
  fi
done < "$repo_dir/home/.tmux.conf"

test -x "$HOME/.tmux/plugins/tpm/tpm"
echo 'Fish and tmux plugins are ready.'
