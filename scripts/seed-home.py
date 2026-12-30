#!/usr/bin/env python3
import argparse
import json
import pathlib
import sys


def main():
    parser = argparse.ArgumentParser(description="Seed the Obunny home configuration.")
    parser.add_argument("--home", required=True)
    parser.add_argument("--flake-path", required=True)
    parser.add_argument("--username", required=True)
    parser.add_argument("--hostname", required=True)
    parser.add_argument("--shell", required=True)
    args = parser.parse_args()

    target = pathlib.Path(args.home) / ".config" / "nix-settings-gui" / "config.json"
    target.parent.mkdir(parents=True, exist_ok=True)
    data = {
        "flake_path": args.flake_path,
        "rebuild_command": "sudo ojuny rebuild",
    }
    if args.shell and args.shell != "bash":
        data["terminal_command"] = "{} -e".format(args.shell)
    target.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    print("seed-home: wrote {}".format(target))
    return 0


if __name__ == "__main__":
    sys.exit(main())
