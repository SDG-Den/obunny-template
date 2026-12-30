goal is to create an ojuny template for kids, managed by parents. 

01-users: same setup as mainline

02-core: less configurable than mainline, keep it simple for parents. nix-connect management by default (which now has integration with nix-settings-gui), the template itself does not have nix-settings-gui, optionally it can have nix-web-gui (disabled by default). 

timelock -> allow parents to set maximum daily screentime globally, as well as set specific screentime for specific applications, these need to provide notifications and should not be hard-closes, we need to find a good, healthy middle-ground on enforcing this, maybe have something to set the strictness? 

03-desktop: simple, app drawer settings allows the parent to set which applications are available in the obunny session. admin-desktop allows the parent to turn on an XFCE session that only users in a specified group have access to. this page also allows optional installation of nix-settings-gui.

it is assumed that the primary user is the parent, and the child gets a non-wheel account with passwordless login. 

04-apps: flatpak needs to not expose flatpak installation to the user in obunny-desktop, and must be handled declaratively. webapps and the browser itself need to be managed by the same browser policy, and the browser page needs to be able to configure both an allow and a denylist that accepts IPs and URLs including wildcards. for the rest, webapps work like on ojuny-template. educational needs to contain various useful apps for kids anywhere between 6 and 14 years old, which is the age-range for ojuny. these apps, when enabled, need to automatically add themselves to the drawer and do not have to be separately configured. the terminal provided via its page is not a host terminal, it is a distrobox sandbox that cannot be escaped, the parent should be able to set which distribution is used inside distrobox for this. 

05-system: this is general system configuration and matches ojuny template. 

autoupdate: on-boot, the system needs to pull and rebuild-switch the most recent remote version as early as possible, so the session the user logs in on is always latest github, this should be toggle-able, and should not inhibit boot on failure. this allows a parent to edit the settings on their own machine even with the child device offline, push the configuration to their git host of choice and have it auto-apply when the device next wakes up. 

