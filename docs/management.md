# Remote management

The Management page owns `nix-connect` and the optional `nix-web-gui`.

`nix-connect` is enabled by default. It self-registers the installed flake path
and hostname, advertises the parent as the initial account and opens its
information, control and SSH ports on the LAN. The parent manages the device
from their own machine, including the nix-settings-gui remote settings flow.

`nix-web-gui` is disabled by default. When enabled it binds to loopback unless
`allowRemote` and a non-empty `allowedGroups` list are configured. The template
writes `/etc/nix-settings-gui/integration.json` with the rebuild command so the
desktop settings GUI and nix-connect remote settings use the same rebuild path
when the Admin desktop page installs `nix-settings-gui`.
