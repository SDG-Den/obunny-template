# Obunny template overview

Status: implemented. This document describes the repository shape.

`obunny-template` is a forkable NixOS flake for a child's device managed by a
parent. It follows the Ojuny template contract: a dendritic flake-parts flake,
one file per settings page, `@menu` and `@option` annotations, generated
hardware, user and host modules found by module name, and the preparation apps
used by the Ojuny installer and nix-connect.

The desktop layer is `obunny-desktop`, imported as a flake input. The template
never copies the desktop layer. The parent is the primary `wheel` account. The
child account is not in `wheel` and logs in without a password.

`nix-connect` is enabled by default and self-registers the installed flake.
`nix-web-gui` is optional and disabled by default. `nix-settings-gui` is not
part of the default installation; the Admin desktop page installs it
optionally.
