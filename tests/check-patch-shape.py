#!/usr/bin/env python3
"""Check that patch modules follow the template patch shape."""

import argparse
import re
import sys
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default=".")
    parser.add_argument("--registry", default=None)
    args = parser.parse_args()
    root = Path(args.root)
    errors = []
    patches = sorted((root / "modules" / "patches").glob("patch-*.nix"))
    for path in patches:
        text = path.read_text(encoding="utf-8")
        if not re.search(r"flake\.modules\.nixos\.patch-[A-Za-z0-9-]+\s*=", text):
            errors.append("{}: missing patch wrapper module".format(path))
        if "@option" in text and re.search(r"lib\.mkIf[\s\S]*@option", text):
            errors.append("{}: @option must not live inside lib.mkIf".format(path))
        if "@option" in text and re.search(r"lib\.mkMerge[\s\S]*@option", text):
            errors.append("{}: @option must not live inside lib.mkMerge".format(path))
    if errors:
        for error in errors:
            print(error, file=sys.stderr)
        return 1
    print("patch shape ok: {} module(s)".format(len(patches)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
