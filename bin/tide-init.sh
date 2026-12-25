#!/usr/bin/bash
# Install the tide configuration from /etc/skel into the current user's home
# directory without overwriting existing files.

# Stop on command errors, undefined variables, and failures anywhere in a pipeline.
set -euo pipefail

deploy_config() {
  local relative source_file target_file
  local files=(
    .vim/vimrc
    .config/tmux/tmux.conf
    .pylintrc
    .infokey
    .local/share/applications/top.desktop
    .local/share/applications/screenfetch.desktop
  )

  for relative in "${files[@]}"; do
    source_file="/etc/skel/$relative"
    target_file=~/"$relative"
    if [[ -e "$target_file" || -L "$target_file" ]]; then
      printf 'skipped %s: %s already exists\n' "$source_file" "$target_file" >&2
      continue
    fi
    mkdir -p -- "$(dirname -- "$target_file")"
    cp -p -- "$source_file" "$target_file"
    printf 'copied %s -> %s\n' "$source_file" "$target_file"
  done
}

pnpm_install() {
  local package=$1
  local command=$2

  if command -v "$command" >/dev/null 2>&1; then
    return
  fi

  if ! command -v pnpm >/dev/null 2>&1; then
    printf 'warning: pnpm not found; skipping %s installation\n' "$package" >&2
    return
  fi

  pnpm add --global --global-bin-dir "$HOME/.local/bin" "$package"
}

install_obsidian() {
  if ! command -v flatpak >/dev/null 2>&1; then
    printf 'warning: flatpak not found; skipping obsidian installation\n' >&2
    return
  fi

  if flatpak info md.obsidian.Obsidian >/dev/null 2>&1; then
    return
  fi

  flatpak remote-modify --enable flathub
  flatpak install flathub md.obsidian.Obsidian
}

deploy_config
pnpm_install @deepseek-ai/dsh dsh
pnpm_install cpplint cpplint
install_obsidian
