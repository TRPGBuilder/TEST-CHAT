#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd -- "$repo_dir"
venv_python="$repo_dir/.venv/bin/python"
declare -a results=()
failed=0

case "${1:-}" in
  "") verify=0 ;;
  --verify) verify=1 ;;
  *) printf 'Usage: bash scripts/setup-cloud.sh [--verify]\n' >&2; exit 2 ;;
esac
if (( $# > 1 )); then
  printf 'Usage: bash scripts/setup-cloud.sh [--verify]\n' >&2
  exit 2
fi

record_result() {
  results+=("$1: $2")
  printf '[%s] %s\n' "$2" "$1"
}

run_stage() {
  local name="$1" status
  shift
  printf '[RUN] %s\n' "$name"
  if "$@"; then
    record_result "$name" OK
  else
    status=$?
    failed=1
    record_result "$name" "FAILED (exit $status)"
    return "$status"
  fi
}

check_home_path() {
  local label="$1" path="$2"
  if [[ -d "$path" && -w "$path" && -x "$path" ]]; then
    printf '[INFO] %s is writable: %s\n' "$label" "$path"
  else
    printf '[INFO] %s is unavailable for writes: %s\n' "$label" "$path"
  fi
}

install_npm() {
  node -e 'process.exit(Number(process.versions.node.split(".")[0]) < 20 ? 1 : 0)' || {
    printf 'The shared npm toolchain requires Node.js 20 or newer.\n' >&2
    return 1
  }
  "$venv_python" scripts/setup-mcp.py
}

check_playwright() {
  bash scripts/run-playwright-mcp.sh --version
}

check_project_mcp() {
  "$venv_python" - "$1" <<'PY'
import json
from pathlib import Path
import subprocess
import sys
import tomllib
from urllib.parse import urlsplit

project = Path.cwd()
config_path = project / ".codex/config.toml"
with config_path.open("rb") as file:
    servers = tomllib.load(file)["mcp_servers"]
expected = servers["playwright"]
cwd = (config_path.parent / expected["cwd"]).resolve()
if (
    expected["command"] != "bash"
    or expected["args"] != ["scripts/run-playwright-mcp.sh"]
    or cwd != project
    or not (cwd / expected["args"][0]).is_file()
):
    sys.exit("Project Playwright configuration does not point to the repository launcher.")

url = urlsplit(servers["context7"]["url"])
if url.scheme != "https" or not url.hostname:
    sys.exit("Project Context7 configuration needs an HTTPS endpoint.")

if sys.argv[1] == "files":
    print("Project MCP configuration and launcher are present and valid.")
    sys.exit(0)


def read_server(name):
    result = subprocess.run(
        ["codex", "mcp", "get", name, "--json"],
        capture_output=True, text=True,
    )
    return json.loads(result.stdout) if result.returncode == 0 else {}

playwright = read_server("playwright")
transport = playwright.get("transport", {})
cwd = transport.get("cwd")
if not (
    playwright.get("enabled") and cwd and Path(cwd).resolve() == project
    and transport.get("command") == expected["command"]
    and transport.get("args") == expected["args"]
):
    sys.exit("Project MCP config is not active in this Codex CLI. Check project trust and session directory.")

context7 = read_server("context7")
if not (
    context7.get("enabled")
    and context7.get("transport", {}).get("url") == servers["context7"]["url"]
):
    sys.exit("The Context7 endpoint is not enabled in the effective Codex config.")
print("Codex CLI resolved the project Playwright launcher and Context7 endpoint.")
PY
}

check_context7() {
  local url http_status
  url="$("$venv_python" -c 'import tomllib; print(tomllib.load(open(".codex/config.toml", "rb"))["mcp_servers"]["context7"]["url"])')" || return
  http_status="$(curl -sS --max-time 10 -o /dev/null -w '%{http_code}' \
    -H 'Accept: application/json, text/event-stream' -H 'Content-Type: application/json' \
    --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"cloud-setup","version":"1"}}}' \
    "$url")" || return
  printf 'Context7 initialize HTTP status: %s\n' "$http_status"
  [[ "$http_status" == 200 ]]
}

check_home_path CODEX_HOME "${CODEX_HOME:-$HOME/.codex}"
check_home_path HOME "$HOME"

if run_stage 'Development tools and Python venv' bash scripts/setup-dev.sh; then
  npm_ready=0
  if run_stage 'Shared npm packages' install_npm; then
    npm_ready=1
  fi
  config_ready=0
  if run_stage 'Repository MCP configuration' check_project_mcp files; then
    config_ready=1
  fi
  if (( verify )); then
    if (( npm_ready )); then
      run_stage 'Local Playwright MCP launcher' check_playwright || :
    else
      record_result 'Local Playwright MCP launcher' SKIPPED
    fi
    if (( config_ready )); then
      run_stage 'Project MCP configuration discovery' check_project_mcp active || :
      run_stage 'Context7 network access' check_context7 || :
    else
      record_result 'Project MCP configuration discovery' SKIPPED
      record_result 'Context7 network access' SKIPPED
    fi
  fi
else
  record_result 'Shared npm packages' SKIPPED
  record_result 'Repository MCP configuration' SKIPPED
  if (( verify )); then
    record_result 'Local Playwright MCP launcher' SKIPPED
    record_result 'Project MCP configuration discovery' SKIPPED
    record_result 'Context7 network access' SKIPPED
  fi
fi
run_stage 'Repository Skills files' bash scripts/setup-skills.sh || :

printf '\nSetup summary\n'
printf '  %s\n' "${results[@]}"
if (( ! verify )); then
  printf 'Runtime checks: not run. Use --verify for discovery and connectivity checks.\n'
fi
if (( failed )); then
  printf 'Result: FAILED. See the failed stages above.\n'
else
  printf 'Result: READY. Confirm tool calls and skill discovery in a new Codex session.\n'
fi
exit "$failed"
