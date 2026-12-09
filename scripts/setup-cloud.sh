#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
command -v codex >/dev/null || {
  printf 'Select a Codex Cloud runtime with the Codex CLI available.\n' >&2
  exit 1
}

INSTALL_CLOUD_CHROMIUM=1 bash "$repo_dir/scripts/setup-dev.sh"
if ! node -e 'process.exit(Number(process.versions.node.split(".")[0]) < 20 ? 1 : 0)'; then
  printf 'Playwright MCP requires Node.js 20 or newer. Select it in the Cloud runtime.\n' >&2
  exit 1
fi
"$repo_dir/.venv/bin/python" "$repo_dir/scripts/setup-mcp.py" "$(command -v chromium)"
bash "$repo_dir/scripts/setup-skills.sh"
codex mcp list
