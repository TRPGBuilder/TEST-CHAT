"""Install the locked Playwright package and add missing Codex MCP settings."""

import fcntl
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

try:
    import tomllib
except ModuleNotFoundError:
    sys.exit("Select Python 3.11 or newer in the Cloud runtime.")

ROOT = Path(__file__).resolve().parents[1]
TOOLCHAIN = ROOT / "toolchain"
PLAYWRIGHT_BIN = TOOLCHAIN / "node_modules/.bin/playwright-mcp"
CONTEXT7_URL = "https://mcp.context7.com/mcp"


def compatible_install(command, expected_packages):
    if not isinstance(command, str):
        return False
    binary = Path(command)
    if not binary.is_absolute() or not os.access(binary, os.X_OK):
        return False
    node_modules = binary.parent.parent
    expected_binary = node_modules / "@playwright/mcp/cli.js"
    if binary.resolve() != expected_binary.resolve():
        return False
    try:
        return all(
            json.loads((node_modules / name / "package.json").read_text())["version"]
            == version
            for name, version in expected_packages.items()
        )
    except (OSError, ValueError, KeyError):
        return False


def ensure_playwright(expected_packages, lock_contents):
    marker = TOOLCHAIN / "node_modules/.cloud-lock-sha256"
    fingerprint = hashlib.sha256(lock_contents).hexdigest()
    if (
        marker.is_file()
        and marker.read_text() == fingerprint
        and compatible_install(str(PLAYWRIGHT_BIN), expected_packages)
    ):
        return
    subprocess.run(
        ["npm", "ci", "--ignore-scripts", "--no-audit", "--no-fund"],
        cwd=TOOLCHAIN,
        check=True,
    )
    if not compatible_install(str(PLAYWRIGHT_BIN), expected_packages):
        sys.exit("The installed Playwright packages do not match the lockfile.")
    marker.write_text(fingerprint)


def setup(config, chromium):
    original = config.read_text() if config.exists() else ""
    servers = tomllib.loads(original).get("mcp_servers", {})
    lock_contents = (TOOLCHAIN / "package-lock.json").read_bytes()
    expected_packages = {
        name.removeprefix("node_modules/"): package["version"]
        for name, package in json.loads(lock_contents)["packages"].items()
        if name
    }
    args = ["--headless", "--isolated", "--executable-path", chromium]
    playwright = servers.get("playwright")
    context7 = servers.get("context7")
    if playwright is not None and (
        playwright.get("enabled") is False
        or playwright.get("args") != args
        or (
            playwright.get("command") != str(PLAYWRIGHT_BIN)
            and not compatible_install(playwright.get("command"), expected_packages)
        )
    ):
        sys.exit("Existing playwright configuration differs. Review it before retrying.")
    if context7 is not None and (
        context7.get("enabled") is False or context7.get("url") != CONTEXT7_URL
    ):
        sys.exit("Existing context7 configuration differs. Review it before retrying.")

    additions = []
    if playwright is None:
        additions.append(
            "[mcp_servers.playwright]\n"
            f"command = {json.dumps(str(PLAYWRIGHT_BIN), ensure_ascii=False)}\n"
            f"args = {json.dumps(args, ensure_ascii=False)}\n"
        )
    if context7 is None:
        additions.append(f'[mcp_servers.context7]\nurl = "{CONTEXT7_URL}"\n')

    updated = original + "\n\n" + "\n".join(additions) if additions else original
    # Validate before installing or writing, including unusual inline TOML tables.
    tomllib.loads(updated)
    if playwright is None or playwright.get("command") == str(PLAYWRIGHT_BIN):
        ensure_playwright(expected_packages, lock_contents)

    if additions:
        with tempfile.NamedTemporaryFile(
            mode="w", encoding="utf-8", dir=config.parent, delete=False
        ) as draft:
            temporary = Path(draft.name)
            try:
                draft.write(updated)
                draft.close()
                if (config.read_text() if config.exists() else "") != original:
                    sys.exit("Codex configuration changed during setup. Run setup again.")
                temporary.replace(config)
            finally:
                temporary.unlink(missing_ok=True)
        print("Added missing MCP settings to", config)
    else:
        print("Reused existing MCP settings in", config)


def main():
    codex_home = Path(os.environ.get("CODEX_HOME") or Path.home() / ".codex").expanduser()
    codex_home.mkdir(parents=True, exist_ok=True)
    config = (codex_home / "config.toml").resolve()
    with (codex_home / ".test-chat-setup.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        setup(config, sys.argv[1])


if __name__ == "__main__":
    main()
