#!/usr/bin/env bash
# Copy the live configs from $HOME into this repo (home/ mirrors $HOME).
# Run this after changing a config, then commit.
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
DEST="$REPO/home"

# Paths relative to $HOME
PATHS=(
  .bashrc
  .bash_profile
  .profile
  .config/hypr
  .config/bash
  .config/uwsm
  .config/lyric-theme
  .config/omenu
  .config/quickshell
  .config/fluidity
  .config/fuzzel
  .config/autostart
  .local/share/omenu
  .local/share/lyric
  .local/bin/omenu
  .config/systemd/user/lyric-crash-watch.service
  .config/systemd/user/lyric-sleep-lock.service
  .config/systemd/user/fcitx5.service
  .config/systemd/user/update-cli-tools.service
  .config/systemd/user/update-cli-tools.timer
  .local/share/applications/trash.desktop
  .local/share/applications/chrome-web.whatsapp.com__-Default.desktop
  .config/alacritty
  .config/ghostty
  .config/kitty
  .config/foot
  .config/nvim
  .config/tmux
  .config/starship.toml
  .config/git
  .config/fish
  .config/btop
  .config/fastfetch
  .config/cava
  .config/doom
  .config/mise
  .config/environment.d
  .config/xdg-terminals.list
  .config/mimeapps.list
  .zshrc
  .gitignore
  .cargo/config.toml
  .config/zed
  .config/herdr/config.toml
  .config/VSCodium/User/settings.json
  .config/VSCodium/User/keybindings.json
  .config/VSCodium/User/snippets
  .config/lazygit
  .config/lazydocker
  .config/htop
  .config/uv
  .config/hatch
  .config/nvtop
  .config/gh/config.yml
  .config/opencode/opencode.json
  .config/opencode/tui.json
  .config/spicetify
  .doom.d
)

# Every lyric-* helper in ~/.local/bin
for f in "$HOME"/.local/bin/lyric-*; do
  [[ $f == *.bak* ]] || ! grep -Iq . "$f" || PATHS+=(".local/bin/${f##*/}")
done

# Never copy these
EXCLUDES=(--exclude='*.bak' --exclude='*.bak.*' --exclude='*.old' --exclude='.git' --exclude='__pycache__' --exclude='rices/')

for p in "${PATHS[@]}"; do
  src="$HOME/$p"
  [[ -e $src ]] || { echo "skip (missing): $p"; continue; }
  mkdir -p "$DEST/$(dirname "$p")"
  if [[ -d $src ]]; then
    rsync -a --delete "${EXCLUDES[@]}" "$src/" "$DEST/$p/"
  else
    rsync -a "$src" "$DEST/$p"
  fi
done

# The gh credential helper lines point at a version-specific mise path; drop them.
# Run `gh auth setup-git` on a new machine instead.
for section in 'credential.https://github.com' 'credential.https://gist.github.com'; do
  git config --file "$DEST/.config/git/config" --remove-section "$section" 2>/dev/null || true
done

# Firefox and Zen: profile folder names are random per machine, so the custom
# CSS and user.js live in firefox/ and zen/ and are copied from whichever
# profile is the default. zen-themes.css is left out: Zen regenerates it from Mods.
source "$REPO/browser-profile.sh"
for browser in firefox zen; do
  if profile="$(browser_default_profile "$browser")"; then
    mkdir -p "$REPO/$browser/chrome"
    rsync -a --delete "${EXCLUDES[@]}" --exclude='*.bak-*' --exclude='zen-themes.css' \
      "$profile/chrome/" "$REPO/$browser/chrome/"
    cp -a "$profile/user.js" "$REPO/$browser/user.js"
    find "$REPO/$browser/chrome" -maxdepth 1 -name '*.css' -exec chmod 644 {} +
  else
    echo "skip (missing): $browser default profile"
  fi
done

# Refuse to continue if anything secret-looking slipped in
if grep -rInE '(API_KEY|TOKEN|SECRET|PASSWORD)=["'\'']?[A-Za-z0-9_-]{16,}|gh[pousr]_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9_-]{20,}' "$DEST" "$REPO/firefox" "$REPO/zen"; then
  echo "!! Possible secret found above. Move it to ~/.bashrc.secrets before committing." >&2
  exit 1
fi

echo "Synced into $DEST"
