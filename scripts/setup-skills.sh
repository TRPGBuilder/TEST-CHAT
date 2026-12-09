#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
skill_dir="$HOME/.agents/skills"

install_skill() (
  name="$1"
  source_dir="$repo_dir/toolchain/skills/$name"
  target_dir="$skill_dir/$name"
  if [[ ! -e "$target_dir" && ! -L "$target_dir" ]]; then
    stage_dir="$(mktemp -d "$skill_dir/.$name.XXXXXX")"
    trap 'rm -rf -- "$stage_dir"' EXIT
    cp -R -- "$source_dir/." "$stage_dir/"
    mv -nT -- "$stage_dir" "$target_dir"
  fi

  if [[ -L "$target_dir" ]] || ! diff -qr -- "$source_dir" "$target_dir" >/dev/null; then
    printf 'Existing skill differs at %s. Review it before retrying.\n' "$target_dir" >&2
    exit 1
  fi
  printf 'Codex skill ready: %s\n' "$name"
)

if (( $# == 0 )); then
  set -- grammar-checker prd-to-onepager
fi
mkdir -p -- "$skill_dir"
for name in "$@"; do
  case "$name" in
    grammar-checker|prd-to-onepager) install_skill "$name" ;;
    *) printf 'Unknown bundled skill: %s\n' "$name" >&2; exit 2 ;;
  esac
done
