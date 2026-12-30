#!/usr/bin/env bash
set -euo pipefail

recovery_dir="${OJUNY_RECOVERY_DIR:?}"
manifest="${OJUNY_MANIFEST:?}"

if [ -d "$recovery_dir" ]; then
  rm -f -- "$recovery_dir/ojuny-recovery.efi" "$recovery_dir/.ojuny-recovery-version" "$recovery_dir/.ojuny-recovery-key"
  rmdir -- "$recovery_dir" 2>/dev/null || true
fi
rm -f -- "$manifest"
sync || true
