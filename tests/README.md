# VM and behaviour checks

The flake checks exercise the default host configuration and the static
feature rules:

- `checks.x86_64-linux.obunny-core` evaluates the default session, nix-connect
  and nix-settings-gui defaults, and the default educational bundle.
- `checks.x86_64-linux.obunny-features` evaluates the timelock and auto update
  services.
- `checks.x86_64-linux.features-static` checks the shared browser policy,
  notification-only timelock, failure-isolated auto update, declarative Flatpak,
  terminal sandbox, educational drawer registration and the `wheel` admin group
  default.

The VM and behaviour matrix that belongs in `ci/vmTests`:

- timelock runs as the primary user and only sends notifications;
- browser and web app policy share the same allow and deny lists;
- the admin XFCE wrapper only starts for members of the allowed group;
- enabled educational bundles add their apps to `desktop.obunny.apps`;
- the terminal is a distrobox desktop entry and no host terminal package is
  added;
- Flatpak refs are installed system-wide without a Flatpak management desktop
  entry;
- the auto update service exits successfully when fetch or rebuild fails.
