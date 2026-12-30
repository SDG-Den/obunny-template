#!/usr/bin/env bash
set -euo pipefail

if [ ! -d /sys/firmware/efi ]; then
  exit 0
fi

command -v efibootmgr >/dev/null 2>&1 || exit 0
efibootmgr >/dev/null 2>&1 || exit 0

entries="$(efibootmgr | awk '/^Boot[0-9A-Fa-f]{4}/ { print }')"
[ -n "$entries" ] || exit 0

printf '%s\n' "$entries" | while IFS= read -r entry; do
  case "$entry" in
    *"Obunny"*|*"Ojuny"*) printf '%s\n' "$entry" ;;
  esac
done >/dev/null
