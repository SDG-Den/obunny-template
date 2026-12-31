#!/usr/bin/env python3
import argparse
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import flake_structure


def load_catalog(root):
    path = pathlib.Path(root) / "modules/backend/05-system/10-hardware-profile.nix"
    if not path.is_file():
        return [], []
    text = path.read_text(encoding="utf-8")
    profiles = re.findall(
        r'\{ vendor = "([^"]+)"; pattern = "([^"]+)"; profile = "([^"]+)"; state = "([^"]+)"; \}',
        text,
    )
    aliases = re.findall(
        r'^\s*\{ vendor = "([^"]+)"; pattern = "([^"]+)"; \}\s*$',
        text,
        re.MULTILINE,
    )
    return profiles, aliases


def profile_for(report, root, forced=None):
    if forced:
        return forced, "tested"
    profiles, aliases = load_catalog(root)
    smbios = report.get("smbios", {}).get("system", {})
    manufacturer = str(smbios.get("manufacturer", "")).lower()
    product = str(smbios.get("product", "")).lower()
    version = str(smbios.get("version", "")).lower()
    vendor = "unknown"
    for alias_vendor, pattern in aliases:
        try:
            if re.match(pattern, manufacturer):
                vendor = alias_vendor
                break
        except re.error:
            continue
    for row_vendor, pattern, profile, state in profiles:
        if row_vendor != vendor:
            continue
        try:
            if re.match(pattern, product) or re.match(pattern, version):
                return profile, state
        except re.error:
            continue
    return "", "unmatched"


def run_output(command):
    result = subprocess.run(command, capture_output=True, text=True, check=False)
    if result.returncode != 0:
        return ""
    return result.stdout.strip()


def device_uuid(device):
    if not device or device.startswith("none"):
        return ""
    source = device.split("[", 1)[0]
    return run_output(["blkid", "-c", "/dev/null", "-s", "UUID", "-o", "value", source])


def normalize_hardware(hardware, target_root):
    if not target_root or os.path.abspath(target_root) == "/":
        return hardware
    for mount in re.findall(r'fileSystems\."([^"]+)"\s*=\s*\{', hardware):
        mount_path = target_root if mount == "/" else os.path.join(target_root, mount.lstrip("/"))
        source = run_output(["findmnt", "-n", "-o", "SOURCE", "--target", mount_path])
        uuid = device_uuid(source)
        if not uuid:
            continue
        pattern = r'(fileSystems\."' + re.escape(mount) + r'"\s*=\s*\{[^}]*?device\s*=\s*")[^"]+(")'
        hardware = re.sub(
            pattern,
            lambda match: match.group(1) + "/dev/disk/by-uuid/" + uuid + match.group(2),
            hardware,
            count=1,
            flags=re.DOTALL,
        )

    swaps = []
    try:
        with open("/proc/swaps", encoding="utf-8") as handle:
            next(handle, None)
            for line in handle:
                device = line.split()[0]
                if not device.startswith("/dev/") or device.startswith("/dev/zram"):
                    continue
                uuid = device_uuid(device)
                if uuid and uuid not in swaps:
                    swaps.append(uuid)
    except OSError:
        pass
    if swaps:
        swap_block = "  swapDevices = [\n" + "\n".join(
            '    {{ device = "/dev/disk/by-uuid/{}"; }}'.format(uuid) for uuid in swaps
        ) + "\n  ];"
        hardware = re.sub(
            r"  swapDevices\s*=\s*\[.*?\];",
            swap_block,
            hardware,
            count=1,
            flags=re.DOTALL,
        )
    return hardware


def hardware_body(root, target_root):
    target = os.path.abspath(target_root)
    hardware_path = pathlib.Path(target) / "etc" / "nixos" / "hardware-configuration.nix"
    configuration_path = pathlib.Path(target) / "etc" / "nixos" / "configuration.nix"
    existed = hardware_path.exists()
    configuration_existed = configuration_path.exists()
    command = ["nixos-generate-config"] if target == "/" else ["nixos-generate-config", "--root", target]
    subprocess.run(command, capture_output=True, text=True, check=False)
    if hardware_path.is_file():
        body = hardware_path.read_text(encoding="utf-8")
        if target != "/":
            if not existed and hardware_path.exists():
                hardware_path.unlink()
            if not configuration_existed and configuration_path.exists():
                configuration_path.unlink()
        return normalize_hardware(body, target)
    fallback = pathlib.Path(target) / "etc" / "nixos" / "hardware-configuration.nix"
    if fallback.is_file():
        return normalize_hardware(fallback.read_text(encoding="utf-8"), target)
    return """{ config, lib, pkgs, modulesPath, ... }: {
  imports = [ ];
  fileSystems."/" = { device = "/dev/disk/by-label/nixos"; fsType = "ext4"; };
  swapDevices = [ ];
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}"""


def firmware_mode(requested):
    if requested:
        return requested
    return "efi" if pathlib.Path("/sys/firmware/efi").exists() else "bios"


def write_modules(root, args, hw_body):
    firmware = firmware_mode(args.firmware)
    extra = ""
    if args.extra_boot_config:
        extra = "\n".join("  " + line for line in pathlib.Path(args.extra_boot_config).read_text().splitlines() if line.strip())
    if firmware == "efi":
        bootloader = """
  flake.modules.nixos.system-bootloader = {
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
%s
  };
""" % ("\n  " + extra.replace("\n", "\n  ") if extra else "")
    elif firmware == "bios":
        device = args.boot_device or "/dev/sda"
        bootloader = """
  flake.modules.nixos.system-bootloader = {
    boot.loader.grub.enable = true;
    boot.loader.grub.device = lib.mkDefault "%s";
    boot.loader.grub.useOSProber = true;
%s
  };
""" % (device, ("\n  " + extra.replace("\n", "\n  ") if extra else ""))
    else:
        bootloader = """
  flake.modules.nixos.system-bootloader = {
    boot.loader.grub.enable = false;
%s
  };
""" % ("\n  " + extra.replace("\n", "\n  ") if extra else "")
    content = (
        "# Generated by scripts/regenerate-hardware.py. Do not edit by hand.\n"
        "{ self, inputs, ... }:\n"
        "{\n"
        "  flake.modules.nixos.system-hardware = %s;\n\n"
        "%s\n"
        "}\n"
    ) % (hw_body, bootloader.lstrip("\n"))
    flake_structure.ensure_hardware(
        root,
        content,
        interactive=not args.non_interactive,
        choice=args.select,
    )


def ensure_facter(root):
    existing = flake_structure.find_facter(root)
    if existing:
        return existing[0]
    if shutil.which("nixos-facter") is None:
        print(
            "regenerate-hardware: nixos-facter not found; hardware profile stays auto/unmatched",
            file=sys.stderr,
        )
        return None
    command = ["nixos-facter"]
    if os.geteuid() != 0:
        if shutil.which("sudo") is None:
            print(
                "regenerate-hardware: nixos-facter needs root and sudo is unavailable; hardware profile stays auto/unmatched",
                file=sys.stderr,
            )
            return None
        command = ["sudo", "nixos-facter"]
    result = subprocess.run(command, capture_output=True, text=True, check=False)
    if result.returncode != 0 or not result.stdout.strip():
        print(
            "regenerate-hardware: nixos-facter failed; hardware profile stays auto/unmatched",
            file=sys.stderr,
        )
        return None
    path = pathlib.Path(root) / "modules" / "facter.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(result.stdout, encoding="utf-8")
    return path


def main():
    parser = argparse.ArgumentParser(description="Regenerate the Obunny hardware modules.")
    parser.add_argument("--root", default=".")
    parser.add_argument("--target-root", default="/")
    parser.add_argument("--firmware", choices=["efi", "bios", "none"], default=None)
    parser.add_argument("--boot-device", default=None)
    parser.add_argument("--extra-boot-config", default=None)
    parser.add_argument("--profile", default=None)
    parser.add_argument("--profile-only", action="store_true")
    parser.add_argument("--non-interactive", action="store_true")
    parser.add_argument("--select", default=None)
    args = parser.parse_args()
    root = os.path.abspath(args.root)

    if not args.profile_only:
        hw_body = hardware_body(root, args.target_root)
        write_modules(root, args, hw_body)

    facter = ensure_facter(root)
    report = {}
    if facter:
        try:
            report = json.loads(pathlib.Path(facter).read_text())
        except Exception:
            report = {}
    profile, state = profile_for(report, root, args.profile)
    if profile and state in ("tested", "untested"):
        if profile.startswith("ojuny-"):
            import_line = "    imports = [ self.modules.nixos.%s ];\n" % profile
        else:
            import_line = "    imports = [ inputs.nixos-hardware.nixosModules.%s ];\n" % profile
    else:
        import_line = "    imports = [ ];\n"
    content = (
        "{ self, inputs, ... }:\n"
        "{\n"
        "  flake.modules.nixos.system-hardware-quirks =\n"
        "    { ... }:\n"
        "    {\n"
        "%s"
        "    };\n"
        "}\n"
    ) % import_line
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
