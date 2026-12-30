#!/usr/bin/env bash
set -euo pipefail

recovery_dir="${OJUNY_RECOVERY_DIR:?}"
recovery_file="${OJUNY_RECOVERY_FILE:?}"
manifest="${OJUNY_MANIFEST:?}"
ukify="${OJUNY_UKIFY:?}"
pki_bundle="${OJUNY_PKI_BUNDLE:-}"
toplevel="${OJUNY_TOPLEVEL:-$(readlink -f /run/current-system)}"

boot_json="$toplevel/boot.json"
if [ ! -f "$boot_json" ]; then
  boot_json="/nix/var/nix/profiles/system/boot.json"
fi
if [ ! -f "$boot_json" ]; then
  echo "ojuny-recovery: no bootspec document found" >&2
  exit 1
fi

install -d "$recovery_dir" "$(dirname "$manifest")"
kernel="$(jq -r '."org.nixos.bootspec.v1".kernel // empty' "$boot_json")"
initrd="$(jq -r '."org.nixos.bootspec.v1".initrd // empty' "$boot_json")"
init="$(jq -r '."org.nixos.bootspec.v1".init // empty' "$boot_json")"
params="$(jq -r '(."org.nixos.bootspec.v1".kernelParams // []) | join(" ")' "$boot_json")"
[ -n "$kernel" ] && [ -n "$init" ] || { echo "ojuny-recovery: bootspec is missing kernel or init" >&2; exit 1; }

cmdline="init=$init${params:+ $params}"
args=(build --linux "$kernel" --cmdline "$cmdline" --os-release /etc/os-release --output "$recovery_file.tmp")
if [ -n "$initrd" ]; then
  args+=(--initrd "$initrd")
fi
"$ukify" "${args[@]}"
chmod 0644 "$recovery_file.tmp"
mv "$recovery_file.tmp" "$recovery_file"

signed=false
if [ -n "$pki_bundle" ] && [ -d "$pki_bundle/keys" ] && command -v sbctl >/dev/null 2>&1; then
  conf="$(dirname "$manifest")/sbctl.conf"
  {
    printf 'keydir: %s/keys\n' "$pki_bundle"
    printf 'guid: %s/GUID\n' "$pki_bundle"
    printf 'files_db: %s/files.json\n' "$pki_bundle"
    printf 'bundles_db: %s/bundles.json\n' "$pki_bundle"
  } >"$conf"
  sbctl --config "$conf" sign -s "$recovery_file" >/dev/null 2>&1 || true
  if sbctl --config "$conf" --json verify "$recovery_file" 2>/dev/null | grep -q '"is_signed": *1'; then
    signed=true
  fi
fi

printf '{"toplevel":"%s","uki":"%s","signed":%s,"generated_at":"%s"}\n' \
  "$toplevel" "$recovery_file" "$signed" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >"$manifest.tmp"
mv "$manifest.tmp" "$manifest"
sync || true
