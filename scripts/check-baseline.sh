#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

nix flake check --no-build
nix build .#prepare-repo .#regenerate-hardware --no-link

printf 'template baseline ok: %s\n' "$(git rev-parse --short HEAD)"
