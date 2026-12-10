"""Install the locked shared npm toolchain inside this repository."""

import fcntl
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

TOOLCHAIN = Path(__file__).resolve().parents[1] / "toolchain"
NPM_CACHE = TOOLCHAIN / ".npm-cache"
PLAYWRIGHT_BIN = TOOLCHAIN / "node_modules/.bin/playwright-mcp"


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


def ensure_playwright(expected_packages, fingerprint):
    marker = TOOLCHAIN / "node_modules/.cloud-lock-sha256"
    if (
        marker.is_file()
        and marker.read_text() == fingerprint
        and compatible_install(str(PLAYWRIGHT_BIN), expected_packages)
    ):
        print("Reused npm packages from the lockfile.")
        return
    subprocess.run(
        [
            "npm", "ci", "--ignore-scripts", "--no-audit", "--no-fund",
            "--cache", str(NPM_CACHE),
        ],
        cwd=TOOLCHAIN,
        check=True,
    )
    if not compatible_install(str(PLAYWRIGHT_BIN), expected_packages):
        sys.exit("The installed Playwright packages do not match the lockfile.")
    marker.write_text(fingerprint)
    print("Installed npm packages from the lockfile.")


def main():
    NPM_CACHE.mkdir(exist_ok=True)
    with (NPM_CACHE / "setup.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        manifest = (TOOLCHAIN / "package.json").read_bytes()
        lock_contents = (TOOLCHAIN / "package-lock.json").read_bytes()
        fingerprint = hashlib.sha256(manifest + b"\0" + lock_contents).hexdigest()
        expected_packages = {
            name.removeprefix("node_modules/"): package["version"]
            for name, package in json.loads(lock_contents)["packages"].items()
            if name
        }
        ensure_playwright(expected_packages, fingerprint)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as error:
        sys.exit(f"Shared npm setup failed: {error}")
