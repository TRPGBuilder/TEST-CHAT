#!/usr/bin/env bash
# Bootstrap the shared tools on Codex Cloud. Run with bash scripts/setup-dev.sh.
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
venv_dir="$repo_dir/.venv"

install_missing_packages() {
  if [[ -x /usr/local/bin/cloud-agent-packages ]]; then
    local -a package_manager=(/usr/local/bin/cloud-agent-packages)
    if (( EUID != 0 )); then
      package_manager=(sudo -n "${package_manager[@]}")
    fi
    "${package_manager[@]}" update
    "${package_manager[@]}" install "$@"
    return
  fi

  printf 'Missing packages: %s\n' "$*" >&2
  printf 'Use a Codex Cloud image with these tools, or install them through your OS package manager and rerun.\n' >&2
  return 1
}

missing_packages=()
command -v git >/dev/null || missing_packages+=(git)
command -v node >/dev/null || missing_packages+=(nodejs)
command -v npm >/dev/null || missing_packages+=(npm)
if ! command -v python3 >/dev/null; then
  missing_packages+=(python3 python3-venv)
elif [[ ! -e "$venv_dir" && ! -L "$venv_dir" ]] &&
    ! python3 -m ensurepip --version >/dev/null 2>&1; then
  missing_packages+=(python3-venv)
fi
if [[ "${INSTALL_CLOUD_CHROMIUM:-0}" == 1 ]] && ! command -v chromium >/dev/null; then
  missing_packages+=(chromium)
fi
if (( ${#missing_packages[@]} )); then
  install_missing_packages "${missing_packages[@]}"
  hash -r
fi

git --version
node --version
npm --version
python3 --version

if [[ ! -e "$venv_dir" && ! -L "$venv_dir" ]]; then
  python_command=python3
  if ! python3 -m ensurepip --version >/dev/null 2>&1; then
    # The OS package may provide venv for the system interpreter only.
    python_command=/usr/bin/python3
    "$python_command" -m ensurepip --version >/dev/null
  fi
  "$python_command" -m venv "$venv_dir"
fi

if [[ ! -f "$venv_dir/pyvenv.cfg" || ! -x "$venv_dir/bin/python" ]]; then
  printf 'Existing path is not a usable Python virtual environment: %s\n' "$venv_dir" >&2
  exit 1
fi
"$venv_dir/bin/python" -c 'import sys; sys.exit(sys.prefix == sys.base_prefix)'
"$venv_dir/bin/python" -m pip --version
printf 'Development tools ready. Activate Python with: source %q\n' "$venv_dir/bin/activate"
