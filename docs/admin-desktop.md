# Admin desktop

The Admin desktop page is off by default. Enabling it adds an XFCE session
named `XFCE Admin`. The session wrapper checks that the logged-in user belongs
to the configured allowed group before starting XFCE. The default group is
`wheel`, so the parent has access and the child account does not. Changing the
group name changes the wrapper check and the group created for the parent.

The same page installs `nix-settings-gui` when its switch is on. The default is
off. When installed, the GUI reads the rebuild command from
`/etc/nix-settings-gui/integration.json`, which the Management page writes.
