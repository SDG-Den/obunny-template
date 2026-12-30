#!/usr/bin/env bash
set -euo pipefail

root="${OJUNY_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
helper="$root/scripts/flake_structure.py"
force=0
hostname=""
state_version="26.11"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --force) force=1; shift ;;
    --hostname) hostname="${2:-}"; shift 2 ;;
    --hostname=*) hostname="${1#*=}"; shift ;;
    --state-version) state_version="${2:-26.11}"; shift 2 ;;
    --state-version=*) state_version="${1#*=}"; shift ;;
    --root) root="$2"; shift 2 ;;
    *) echo "create-new-system: unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [ -z "$hostname" ]; then
  hostname="$(hostname -s 2>/dev/null || echo ojuny)"
  read -rp "Hostname [$hostname]: " answer || true
  hostname="${answer:-$hostname}"
fi
if [ -f "$root/modules/05-system/00-host.nix" ] && [ "$force" -eq 0 ] && ! grep -q "flake.nixosConfigurations.$hostname =" "$root/modules/05-system/00-host.nix"; then
  echo "create-new-system: updating $root/modules/05-system/00-host.nix"
fi

python3 "$helper" --root "$root" --non-interactive ensure-configuration \
  --hostname "$hostname" --state-version "$state_version" \
  --repo-path "repos/nix-flake" \
  --fallback modules/05-system/01-configuration.nix >/dev/null
python3 "$helper" --root "$root" --non-interactive host \
  --hostname "$hostname" --clone-path "repos/nix-flake" >/dev/null
python3 "$helper" --root "$root" --non-interactive ensure-imports \
  --name users --name system-configuration >/dev/null
echo "create-new-system: ready for host $hostname"
