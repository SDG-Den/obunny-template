# obunny-template

The Ojuny template for a child's NixOS machine managed by a parent. It uses the
Obunny desktop session provided by `obunny-desktop`, keeps the parent as the
primary account, and gives the child a non-wheel account with passwordless
login.

## Install

Fork the repository and run the setup app:

```console
$ nix run .#setup
```

The setup app clones the fork, runs `generate-hw`, `generate-user` and
`create-new-system`, seeds the home configuration with `seed-home`, and offers
`nixos-rebuild boot`. The `prepare-repo`, `regenerate-hardware` and
`ojuny-bootorder` apps are exposed for the Ojuny installer and nix-connect.

To check a fork before installing it:

```console
$ nix run .#check
$ nix run .#check -- --system
```

## Configuration

Every settings page is a `@menu` module under `modules/`. The template installs
`nix-settings-gui` by default for the parent account. `nix-connect` is enabled
by default for LAN device management and remote settings. `nix-web-gui` is
optional and disabled by default. The parent account also gets
`xfce4-terminal` and an unrestricted Firefox browser in its user profile. The
Admin desktop page adds an optional XFCE session restricted to the `wheel`
group; it is disabled by default.

## Pages

- Users: parent and child accounts.
- Core: display, input, git, Nix, management, audio and timelock.
- Desktop: styling, screensaver, app drawer and admin desktop.
- Apps: applications, terminal sandbox, office, Flatpak, educational bundles,
  web apps and browser policy.
- System: configuration, networking, Bluetooth, graphics, power, lock,
  Plymouth, hardware profile, Secure Boot and auto update.

## Limits

- The child Obunny session has no host terminal; the terminal page provides a
  distrobox sandbox. The parent account has `xfce4-terminal` in its user
  profile regardless of session.
- Flatpak is declarative and is not exposed as a management interface in the
  session.
- Timelock notifications never hard-close applications.
- Auto update failures never block boot.

## Documentation

- `docs/00-overview.md`
- `docs/01-architecture.md`
- `docs/02-settings-menu.md`
- `docs/03-host-setup.md`
- `docs/management.md`
- `docs/parental-controls.md`
- `docs/educational-bundles.md`
- `docs/browser-policy.md`
- `docs/terminal-sandbox.md`
- `docs/admin-desktop.md`
- `docs/autoupdate.md`
- `docs/12-flake-module-contract.md`
- `docs/module-tree.md`

## License

GNU General Public License version 3. See `LICENSE`.
