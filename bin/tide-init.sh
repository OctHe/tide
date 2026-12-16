#!/usr/bin/bash
# Install the tide configuration into the current user's home directory.
#
# When run from a repository checkout, the files under skel/ are used.  The
# installed copy reads the files owned by the tide RPM in /etc/skel, so
# unrelated distribution skel files are not copied over the user's own files.

set -euo pipefail

package="tide"
home=${HOME:?HOME is not set}
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_dir=$(cd -- "$script_dir/.." && pwd)

if [[ -d "$repo_dir/skel" ]]; then
  skel="$repo_dir/skel"
  mapfile -t files < <(cd -- "$skel" && find . -type f -printf '%P\n' | LC_ALL=C sort)
else
  if ! command -v rpm >/dev/null 2>&1; then
    printf 'error: cannot find the files installed by %s: rpm is not available\n' "$package" >&2
    exit 1
  fi
  skel=/etc/skel
  mapfile -t files < <(rpm -ql "$package" 2>/dev/null | sed -n 's#^/etc/skel/##p' | LC_ALL=C sort)
fi

if (( ${#files[@]} == 0 )); then
  printf 'error: no configuration files found for %s\n' "$package" >&2
  exit 1
fi

for relative in "${files[@]}"; do
  source_file="$skel/$relative"
  [[ -f "$source_file" ]] || continue
  target_file="$home/$relative"
  mkdir -p -- "$(dirname -- "$target_file")"
  cp -p -- "$source_file" "$target_file"
  printf 'copied %s -> %s\n' "$source_file" "$target_file"
done

install_dsh() {
  if command -v dsh >/dev/null 2>&1; then
    return
  fi

  if ! command -v npm >/dev/null 2>&1; then
    printf 'warning: npm not found; skipping dsh installation\n' >&2
    return
  fi

  local npm_prefix
  npm_prefix=$(npm prefix --global)
  if (( EUID == 0 )) || [[ -w "$npm_prefix" ]]; then
    npm install --global @deepseek-ai/dsh
  elif command -v sudo >/dev/null 2>&1; then
    # npm's global prefix is usually root-owned.
    sudo "$(command -v npm)" install --global @deepseek-ai/dsh
  else
    printf 'warning: %s is not writable; skipping dsh installation\n' "$npm_prefix" >&2
  fi
}

install_dsh
