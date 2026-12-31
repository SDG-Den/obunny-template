# Remote management

The Management page owns `nix-connect` and the optional `nix-web-gui`.

`nix-connect` is enabled by default and uses the primary parent account as the
initial and local management account. The parent account owns the installed
flake checkout, the git configuration and the nix-connect registration; the
child account is not a member of the nix-connect control group. The
registration repository uses the configured repository URL when set, otherwise
the local flake path. The parent can configure the repository URL on the
Management page or through the generated configuration so remote settings work
from the parent device. The nix-connect GUI is enabled by default and appears
in the drawer only for the parent account.

`nix-web-gui` is disabled by default. Loopback is the default binding. The
parent-facing switch for remote access derives the listen address and firewall
port and requires the `wheel` allowed group. The installed flake path is passed
as the default flake path. The template installs `nix-settings-gui` by default
for the parent account; the Admin desktop page owns that switch.
