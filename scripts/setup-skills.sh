#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
if (( $# == 0 )); then
  set -- grammar-checker prd-to-onepager
fi

result=0
for name in "$@"; do
  case "$name" in
    grammar-checker|prd-to-onepager)
      path="$repo_dir/.agents/skills/$name/SKILL.md"
      if [[ -f "$path" && -s "$path" && -r "$path" ]]; then
        printf 'Repository skill ready for discovery: %s\n' "$name"
      else
        printf 'Repository skill is missing or unreadable: %s\n' "$path" >&2
        result=1
      fi
      ;;
    *)
      printf 'Unknown bundled skill: %s\n' "$name" >&2
      result=1
      ;;
  esac
done
exit "$result"
