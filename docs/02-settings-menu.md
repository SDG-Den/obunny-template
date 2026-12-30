# 02 - Settings menu

Every page is one `.nix` file with an `@menu` header. The GUI reads the page
only when the header is present. `@option` comments sit directly above the
assignment they describe.

| Category | Pages |
|---|---|
| `01-Users` | user, commonsettings |
| `02-Core` | display, input, git, nix, management, audio, timelock |
| `03-Desktop` | styling, screensaver, appdrawer, admin-desktop |
| `04-Apps` | applications, terminal-sandbox, office, flatpak, educational, webapps, browser |
| `05-System` | configuration, networking, bluetooth, graphics, power, lock, plymouth, facter, secureboot, autoupdate |

The core pages are deliberately smaller than the full Ojuny template. The
parent-facing controls are the settings that matter for the child device:
session access, screen time, app availability, browser policy, admin session,
management and auto update.

The `00-hardware`, `00-host`, `00-imports`, `_00-ssh-test` and
`backend/00-hardware-quirks` files carry no menu.
