#!/usr/bin/bash
# Collect the current user's configuration files back into the repository.
#
# Every file in skel/ is copied from the same relative path under $HOME.  This
# is a repository development helper; the RPM does not install it.

set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
skel="$repo/skel"
home=${HOME:?HOME is not set}
dry_run=0

usage() {
  printf 'usage: %s [--dry-run]\n' "${0##*/}"
}

case ${1:-} in
  "") ;;
  -n|--dry-run) dry_run=1 ;;
  -h|--help)
    usage
    exit 0
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac
if (( $# > 1 )); then
  usage >&2
  exit 2
fi

if [[ ! -d "$skel" ]]; then
  printf 'error: %s does not exist\n' "$skel" >&2
  exit 1
fi

while IFS= read -r -d '' repo_file; do
  relative=${repo_file#"$skel"/}
  home_file="$home/$relative"
  if [[ ! -f "$home_file" ]]; then
    printf 'skip %s (not found)\n' "$home_file"
    continue
  fi
  if (( dry_run )); then
    printf 'would copy %s -> %s\n' "$home_file" "$repo_file"
  else
    cp -p -- "$home_file" "$repo_file"
    printf 'copied %s -> %s\n' "$home_file" "$repo_file"
  fi
done < <(find "$skel" -type f -print0 | sort -z)
