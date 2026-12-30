#!/usr/bin/env python3
import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import flake_structure

PROFILES = {
    ("LENOVO", "20"): "lenovo-thinkpad",
    ("Framework", "Laptop"): "framework-13",
    ("Apple Inc.", "MacBook"): "apple-silicon",
}


def profile_for(report, forced=None):
    if forced:
        return forced
    smbios = report.get("smbios", {}).get("system", {})
    vendor = str(smbios.get("manufacturer", ""))
    product = str(smbios.get("product", "")) or str(smbios.get("version", ""))
    for (vendor_prefix, product_prefix), slug in PROFILES.items():
        if vendor.startswith(vendor_prefix) and product.startswith(product_prefix):
            return slug
    return ""


def main():
    parser = argparse.ArgumentParser(description="Regenerate the Obunny hardware quirks module.")
    parser.add_argument("--root", default=".")
    parser.add_argument("--profile", default=None)
    parser.add_argument("--profile-only", action="store_true")
    parser.add_argument("--non-interactive", action="store_true")
    parser.add_argument("--select", default=None)
    args = parser.parse_args()
    root = os.path.abspath(args.root)
    facter = flake_structure.find_facter(root)
    report = {}
    if facter:
        try:
            report = json.loads(facter[0].read_text())
        except Exception:
            report = {}
    profile = profile_for(report, args.profile)
    if profile:
        content = (
            "{ self, inputs, ... }:\n"
            "{\n"
            "  flake.modules.nixos.system-hardware-quirks = {\n"
            "    imports = [ inputs.nixos-hardware.nixosModules.{} ];\n"
            "  };\n"
            "}\n"
        ).format(profile)
    else:
        content = (
            "{ self, inputs, ... }:\n"
            "{\n"
            "  flake.modules.nixos.system-hardware-quirks = {\n"
            "    imports = [ ];\n"
            "  };\n"
            "}\n"
        )
    path = flake_structure.ensure_quirks(
        root,
        content,
        interactive=not args.non_interactive,
        choice=args.select,
    )
    print("regenerate-hardware: wrote {}".format(path))
    return 0


if __name__ == "__main__":
    sys.exit(main())
