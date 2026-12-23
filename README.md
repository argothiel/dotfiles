# Dotfiles

Personal configuration for Bash, Fish, Git, tmux and Neovim on Ubuntu/WSL.

## Install user configuration

Run from the repository as your regular user:

```sh
./install.sh
```

This links the configuration into your home directory and installs missing Fish
and tmux plugins. It requires `bash`, `curl`, `fish` and `git`. Existing correct
links are kept. Conflicting files or directories stop the operation before any
links are changed. Review those files first; to preserve them in
`~/.local/state/dotfiles/backups/` and replace them with links, use:

```sh
./install.sh --backup
```

Individual steps are available as `./install.sh --links` and
`./install.sh --plugins`. Fish plugin installation restores missing files without
updating complete plugins; the tmux step clones missing plugin repositories.
The tmux installer reads the single-quoted
`set -g @plugin 'owner/repository'` declarations from `home/.tmux.conf`.

## System packages

From a root shell, run `./install.sh --system` in the repository. This step
supports Ubuntu, installs the declared packages, and configures the Google Cloud
APT source without duplicate entries. It installs a validated Neovim AppImage
only when `nvim` is absent from `PATH`, preserving existing source builds.
tmux comes from Ubuntu packages; manually installed binaries earlier in `PATH`
retain priority.

The user and system steps are separate: the scripts never request privileges.
Google Cloud login (`gcloud init`) and a login-shell change (`chsh -s /usr/bin/fish`)
are optional, interactive steps to perform as your regular user. Installation
does not change the system timezone.

For a current upstream lazygit release, run `./install-lazygit-ubuntu.sh` as your
regular user after installing `curl` and `jq`. It validates the downloaded binary
before installing it into `~/bin`. Alternatively, Ubuntu releases with a lazygit
package can install it through APT.

## Configuration and local state

- Commit `home/.config/fish/fish_plugins` and `home/.config/nvim/lazy-lock.json`
  together with configuration changes. The former declares Fish plugins; the
  latter records Neovim plugin revisions. Use `:Lazy restore` to restore them.
- Fisher-generated files and `fish_variables` are ignored. Own Fish functions
  and snippets remain visible to Git. Permanent defaults such as `EDITOR` and
  user executable paths live in `conf.d/dotfiles-environment.fish`.
- Machine-specific values and secrets stay outside the repository. Fish loads
  `~/.sh_secrets.local`; Bash loads `~/.sh_secrets` and `~/.shrc.local`.
  Existing universal variables, including Node version preferences, remain local.
- Bash uses the SSH agent supplied by its session or SSH forwarding. It does not
  start an agent or add keys on each shell launch; configure an agent at session
  level when needed and use `ssh-add` to load keys.
- tmux copying uses `xsel` and the X11 clipboard (including WSLg). Fish fzf previews
  use `bat`, `batcat`, or plain `cat`, according to availability.

After editing tmux configuration, reload it with prefix followed by `r`. Start a
new Fish shell to load its configuration, and restart Neovim for editor changes.
