#!/usr/bin/env python3
"""Static feature checks for the Obunny template."""

import argparse
import sys
from pathlib import Path


def read(root, path):
    return (root / path).read_text(encoding="utf-8")


def check(root):
    errors = []

    options = read(root, "modules/backend/00-options.nix")
    if 'default = "wheel";' not in options:
        errors.append("admin desktop default group is not wheel")
    if "age6to8" not in options or "age9to11" not in options or "age12to14" not in options:
        errors.append("educational age bundles are incomplete")
    if "disableWheel" in options:
        errors.append("unexpected option")

    browser = read(root, "packages/browser-policy.nix")
    for needle in ("URLAllowlist", "URLBlocklist", "WebsiteFilter", "Exceptions"):
        if needle not in browser:
            errors.append("browser policy is missing " + needle)

    timelock = read(root, "packages/timelock.nix")
    if "notify-send" not in timelock and "libnotify" not in timelock:
        errors.append("timelock does not send notifications")
    if "kill " in timelock or "pkill" in timelock:
        errors.append("timelock must not hard-close applications")

    autoupdate = read(root, "packages/autoupdate.nix")
    if "fetch failed" not in autoupdate or "continuing boot" not in autoupdate:
        errors.append("autoupdate does not isolate failures")

    flatpak = read(root, "modules/backend/04-apps/04-flatpak-backend.nix")
    if "bazaar" in flatpak.lower() or "flatpak-gui" in flatpak.lower():
        errors.append("flatpak backend exposes a management UI")

    sandbox = read(root, "packages/terminal-sandbox.nix")
    if "distrobox" not in sandbox or "obunny-terminal" not in sandbox:
        errors.append("terminal sandbox is not a distrobox terminal")

    apps = read(root, "modules/backend/00-apps.nix")
    if "age6to8" not in apps or "enabledBundles" not in apps:
        errors.append("educational bundles do not feed the drawer")

    return errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default=".")
    args = parser.parse_args()
    root = Path(args.root)
    errors = check(root)
    if errors:
        for error in errors:
            print("feature check: " + error, file=sys.stderr)
        return 1
    print("obunny feature checks ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
