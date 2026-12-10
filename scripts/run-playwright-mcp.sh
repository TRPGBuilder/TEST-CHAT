#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
chromium="$(command -v chromium)" || {
  printf 'Playwright MCP requires Chromium in the Cloud runtime.\n' >&2
  exit 1
}
# Chromium still writes Crashpad and cache data when the MCP profile is isolated.
browser_state="$repo_dir/toolchain/.playwright-state"
(umask 077; mkdir -p -- "$browser_state/config" "$browser_state/cache")
export XDG_CONFIG_HOME="$browser_state/config" XDG_CACHE_HOME="$browser_state/cache"
exec "$repo_dir/toolchain/node_modules/.bin/playwright-mcp" \
  --headless --isolated --executable-path "$chromium" "$@"
