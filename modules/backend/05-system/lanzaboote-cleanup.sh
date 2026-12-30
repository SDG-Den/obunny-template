#!/usr/bin/env bash
set -euo pipefail

mount="${OJUNY_BOOT_MOUNT:?}"
[ -d "$mount/EFI" ] || exit 0

removed=0
for path in \
  "$mount"/EFI/Linux/nixos-generation-*.efi \
  "$mount"/EFI/nixos/kernel-*.efi \
  "$mount"/EFI/nixos/initrd-*.efi
do
  [ -e "$path" ] || continue
  rm -f -- "$path"
  removed=1
done

if [ "$removed" -eq 1 ]; then
  sync || true
fi
