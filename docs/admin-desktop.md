# Admin desktop

The Admin desktop XFCE session is disabled by default. Enabling it adds an XFCE
session named `XFCE Admin` through the NixOS desktop manager session list,
replacing the stock unrestricted XFCE session. The session wrapper checks that
the logged-in user belongs to the configured allowed group before starting
XFCE. The default group is `wheel`. The check is also installed in the shared
Xsesson wrapper `sessionCommands` so a local `~/.xsession` file cannot bypass
it.

The parent account receives `xfce4-terminal`, regular `firefox`, and
`nix-settings-gui` in its user profile regardless of which session it uses.
They are not installed in the child account's user profile and are not added
to the child's Obunny drawer. `nix-settings-gui` is installed by default; its
switch on the page can turn it off. The GUI uses the upstream
`services.nix-settings-gui.integration` options.

The parent is the primary, admin and management account and is a member of
`wheel`. The child is not in `wheel` and cannot start the admin session. The
child keeps the automatic Obunny session login.
