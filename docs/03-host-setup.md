# 03 - Host setup

`scripts/setup.sh` clones a fork and runs the generators. The generated files
are found by their flake module names, not by a fixed path:

- `system-hardware` and `system-bootloader`
- `users`
- `system-configuration`
- `host-imports`
- `system-hardware-quirks`
- `nixosConfigurations.<host>`

`generate-hw` writes the hardware and bootloader modules and the discovered
`facter.json`. `regenerate-hardware` also runs `nixos-facter` and writes
`modules/facter.json` when it is missing, then selects the matching
nixos-hardware profile from that report. `generate-user` writes the parent
account and keeps the child account with a locked host shell and passwordless
login. `create-new-system` writes the hostname, host registration and imports.
`seed-home` writes `<home>/.config/nix-settings-gui/config.json` with
`flake_path` and `rebuild_command`; the template installs the settings GUI by
default for the parent account.

The setup app lists branches with `git ls-remote --heads`, accepts `--branch`
or `OJUNY_BRANCH`, validates the branch name with `git check-ref-format`, and
offers `nixos-rebuild boot` at the end.
