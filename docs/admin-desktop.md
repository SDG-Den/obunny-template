# Admin desktop

The Admin desktop XFCE session is disabled by default. Enabling it adds an XFCE
session named `XFCE Admin` through the NixOS desktop manager session list,
replacing the stock unrestricted XFCE session. The session wrapper checks that
the logged-in user belongs to the configured allowed group before starting
XFCE. The default group is `wheel`. The check is also installed in the shared
Xsesson wrapper `sessionCommands` so a local `~/.xsession` file cannot bypass
it.

The parent account receives `xfce4-terminal`, regular `firefox`, and
`nix-settings-gui` in its user profile regardless of which session it uses, and
the app drawer shows those entries only for the primary parent account. They
are not installed in the child account's user profile and are not added to the
child's Obunny drawer. `nix-settings-gui` is installed by default; its switch on
the page can turn it off. The GUI uses the upstream
`services.nix-settings-gui.integration` options and the `ojuny` CLI is
installed with it so rebuilds work.

The parent is the primary, admin and management account and is a member of
`wheel`. The child is not in `wheel` and cannot start the admin session. The
child keeps the automatic Obunny session login. Wi-Fi and Bluetooth setup
entries are available in the shared drawer to both accounts.

The app drawer is an allow-list. Applications enabled by their own page toggles
add themselves to `ojuny.obunny.drawer.allow`; turning a toggle off removes
them. Applications installed on the Applications page do not appear unless
their id is added to the allow-list. The drawer page lists the current allowed
applications for manual additions.
