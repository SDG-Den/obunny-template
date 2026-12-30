#!/usr/bin/env bash
set -euo pipefail

boot_mount="${OJUNY_BOOT_MOUNT:?}"
helper_dir="${OJUNY_HELPER_DIR:?}"
entry_file="${OJUNY_ENTRY_FILE:?}"
refind_assets="${OJUNY_REFIND_ASSETS:?}"

install -d "$helper_dir"
cp -r --no-preserve=mode,ownership "$refind_assets"/. "$helper_dir/"
if [ ! -f "$helper_dir/refind.conf" ]; then
  cat >"$helper_dir/refind.conf" <<'EOF'
timeout 0
scanfor internal
EOF
fi
install -d "$(dirname "$entry_file")"
cat >"$entry_file" <<'EOF'
title Other systems
efi /EFI/ojuny/multiboot/refind_x64.efi
sort-key o_other_systems
EOF
sync || true
