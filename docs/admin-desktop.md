# Admin desktop

The Admin desktop page is off by default. Enabling it adds an XFCE session
named `XFCE Admin` through the NixOS desktop manager session list, replacing
the stock unrestricted XFCE session. The session wrapper checks that the
logged-in user belongs to the configured allowed group before starting XFCE.
The default group is `wheel`. The check is also installed in the shared Xsesson
wrapper `sessionCommands` so a local `~/.xsession` file cannot bypass it.

The same page installs `nix-settings-gui` when its switch is on. The default is
off. The GUI uses the upstream `services.nix-settings-gui.integration` options
and is not added to the child's Obunny drawer. The XFCE module installs
`xfce4-terminal` for the rebuild command.

The parent is the primary, admin and management account and is a member of
`wheel`. The child is not in `wheel` and cannot start the admin session.
