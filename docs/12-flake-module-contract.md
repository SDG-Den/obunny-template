# 12 - Flake module contract

Ojuny tools find generated modules by their flake module name:

- `flake.modules.nixos.system-configuration`
- `flake.modules.nixos.users`
- `flake.modules.nixos.host-imports`
- `flake.modules.nixos.system-hardware`
- `flake.modules.nixos.system-bootloader`
- `flake.modules.nixos.system-hardware-quirks`
- `flake.nixosConfigurations.<host>`

The fallback paths remain under `modules/` for a flattened fork.

The template exposes the preparation apps:

- `prepare-repo`
- `regenerate-hardware`
- `seed-home`
- `ojuny-bootorder`
- `setup`
- `check`

`ojuny.repoPath` is projected to `/etc/ojuny/flake-path` and exported as
`OJUNY_REPO_PATH`. Annotated options stay in a plain attribute set or directly
inside `lib.mkIf`.
