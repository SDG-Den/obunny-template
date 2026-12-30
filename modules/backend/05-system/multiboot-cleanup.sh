#!/usr/bin/env bash
set -euo pipefail

helper_dir="${OJUNY_HELPER_DIR:?}"
entry_file="${OJUNY_ENTRY_FILE:?}"

rm -rf -- "$helper_dir"
rm -f -- "$entry_file"
rmdir -- "$(dirname "$helper_dir")" 2>/dev/null || true
sync || true
