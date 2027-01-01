#!/usr/bin/env python3
"""Static feature checks for the Obunny template."""

import argparse
import sys
from pathlib import Path


def read(root, path):
    return (root / path).read_text(encoding="utf-8")


def check(root):
    errors = []

    options = read(root, "modules/backend/00-options.nix")
    if 'default = "wheel";' not in options:
        errors.append("admin desktop default group is not wheel")
    if "age6to8" not in options or "age9to11" not in options or "age12to14" not in options:
        errors.append("educational age bundles are incomplete")
    if "disableWheel" in options:
        errors.append("unexpected option")

    apps = read(root, "modules/backend/00-apps.nix")
    if "appCatalog" not in apps or "bundleIds" not in apps:
        errors.append("app catalog is missing")
    if "ojuny.obunny.appEntries" not in apps or "desktop.obunny.apps" not in apps:
        errors.append("app entry registry wiring is missing")
    if "ojuny.obunny.drawer.allow" not in apps or "drawer.hidden" in apps:
        errors.append("drawer is not filtered by an allow-list")
    if "baseCatalog" not in apps or "gnome-disk-utility" not in apps:
        errors.append("base application catalog entry is missing")
    if "mkForce" in apps:
        errors.append("app registry must merge normally, not use mkForce")
    if "drawer.apps.office" in apps or "drawer.apps.office" in options:
        errors.append("duplicate office drawer switch remains")
    if "hidden = mkOption" in options or "allow = mkOption" not in options:
        errors.append("drawer option is not an allow-list")

    browser = read(root, "packages/browser-policy.nix")
    for needle in ("URLAllowlist", "URLBlocklist", "WebsiteFilter", "Exceptions"):
        if needle not in browser:
            errors.append("browser policy is missing " + needle)
    if "defaultDeny" not in browser:
        errors.append("browser policy does not implement default-deny activation")

    browser_backend = read(root, "modules/backend/04-apps/07-browser-backend.nix")
    for needle in ("programs.firefox.package", "firefox-esr", "programs.chromium", "services.blocky", "browserDesktop"):
        if needle not in browser_backend:
            errors.append("browser backend is missing " + needle)
    if "managed/obunny.json" in browser_backend:
        errors.append("browser backend writes the old policy path directly")
    page = read(root, "modules/04-apps/07-browser.nix")
    if 'itemType = "string"' not in page or "dnsFilter" not in page:
        errors.append("browser page lacks string list or DNS filter option")

    webapps_page = read(root, "modules/04-apps/06-webapps.nix")
    if "chromium-webapps.homeManagerModules.default" not in webapps_page:
        errors.append("webapps do not use upstream chromium-webapps")
    if "--app" in webapps_page:
        errors.append("webapps still use custom --app wrapper")
    if "packages/webapps.nix" in apps:
        errors.append("app composer still uses custom webapps package")

    timelock = read(root, "packages/timelock.py")
    for forbidden in ("getactivewindow", "focusing-client", "dispatch", "killclient", "pkill", "terminate-session"):
        if forbidden in timelock:
            errors.append("timelock contains forbidden call " + forbidden)
    if "all-clients" not in timelock:
        errors.append("timelock does not query all-clients")
    if "LockedHint" not in timelock:
        errors.append("timelock does not check LockedHint")
    timelock_backend = read(root, "modules/backend/02-core/07-timelock-backend.nix")
    if "User = config.ojuny.primaryUser" in timelock_backend:
        errors.append("timelock still runs as the primary user")
    if "targetUser" not in timelock_backend or "StateDirectory" not in timelock_backend:
        errors.append("timelock backend lacks child target or state directory")

    autoupdate = read(root, "packages/autoupdate.nix")
    if "fetch failed; skipping update" not in autoupdate:
        errors.append("autoupdate does not isolate fetch failures")
    autoupdate_backend = read(root, "modules/backend/05-system/10-autoupdate-backend.nix")
    if "system.autoUpgrade" not in autoupdate_backend or "upgrade = false" not in autoupdate_backend:
        errors.append("autoupdate does not use upstream system.autoUpgrade with pinned lock")

    flatpak = read(root, "modules/backend/04-apps/04-flatpak-backend.nix")
    if "nix-flatpak" not in flatpak or "services.flatpak" not in flatpak:
        errors.append("flatpak backend does not use upstream nix-flatpak")
    if "bazaar" in flatpak.lower() or "flatpak install" in flatpak or "flatpak remote-add" in flatpak:
        errors.append("flatpak backend exposes management or custom install commands")

    terminal = read(root, "modules/backend/04-apps/02-terminal-sandbox-backend.nix")
    if "virtualisation.oci-containers" not in terminal or "podman" not in terminal:
        errors.append("terminal sandbox is not a declarative Podman container")
    if "distrobox" in terminal:
        errors.append("terminal sandbox still uses distrobox")
    if "/.local/share 0755" not in terminal or "systemd-tmpfiles-resetup.service" not in terminal:
        errors.append("terminal sandbox volume parent directories are not created before start")
    if "config.users.users.${child}.group" not in terminal:
        errors.append("terminal sandbox tmpfiles rule does not use the child primary group")

    drawer = read(root, "modules/03-desktop/03-appdrawer.nix")
    if "ojuny.obunny.drawer.apps.browser = false;" not in drawer:
        errors.append("browser is not hidden from the drawer by default")
    if "ojuny.obunny.drawer.allow = [ ];" not in drawer or "Hidden applications" in drawer:
        errors.append("drawer page does not expose the allow-list")
    apps_page = read(root, "modules/backend/00-apps.nix")
    if "obunny-wifi.desktop" not in apps_page or "obunny-bluetooth.desktop" not in apps_page:
        errors.append("wifi or bluetooth drawer entries are missing")
    webapps_page = read(root, "modules/04-apps/06-webapps.nix")
    flatpak_page = read(root, "modules/04-apps/04-flatpak.nix")
    if "keyEditable" in webapps_page or "keyEditable" in flatpak_page:
        errors.append("app table field names are still editable")
    if '"appId"' not in flatpak_page or "appId = mkOption" not in options:
        errors.append("flatpak app id is not its own editable field")
    styling = read(root, "modules/03-desktop/01-styling.nix")
    if "desktop.obunny.stylix.enable" in styling:
        errors.append("separate Obunny theme switch remains")
    if 'stylix.fonts.sansSerif.name = "Nunito";' not in styling or "pkgs.nunito" not in styling:
        errors.append("styling font default is missing")
    nix_page = read(root, "modules/02-core/04-nix.nix")
    if "services.nix-cache-discovery.enable = true;" not in nix_page:
        errors.append("LAN cache is not enabled by default")
    if "services.nix-cache-discovery.receive-only = true;" not in nix_page:
        errors.append("LAN cache is not in download-only mode by default")
    if "services.nix-cache-discovery.port = 5055;" not in nix_page:
        errors.append("LAN cache port does not match the device mesh")
    regenerate = read(root, "scripts/regenerate-hardware.py")
    if "nixos-facter" not in regenerate or "def ensure_facter" not in regenerate:
        errors.append("regenerate-hardware does not generate the facter report")
    generate_hw = read(root, "scripts/generate-hw.sh")
    if "nixos-facter failed" not in generate_hw:
        errors.append("generate-hw does not report facter failure")
    packages = read(root, "modules/flake/packages.nix")
    if "pkgs.sudo" not in packages:
        errors.append("regenerate-hardware wrapper lacks sudo")
    autoupdate_backend = read(root, "modules/backend/05-system/10-autoupdate-backend.nix")
    if "safe.directory = repoPath;" not in autoupdate_backend:
        errors.append("auto-update does not mark the flake repository safe for root")
    admin = read(root, "modules/backend/03-desktop/04-admin-desktop-backend.nix")
    admin_page = read(root, "modules/03-desktop/04-admin-desktop.nix")
    if "ojuny.obunny.adminDesktop.enable = false;" not in admin_page:
        errors.append("admin desktop XFCE session is not disabled by default")
    if "xfce-admin" not in admin or "obunny-xfce-admin-session" in admin:
        errors.append("admin session still uses the custom wrapper")
    if "services.xserver.desktopManager.session" not in admin:
        errors.append("admin session is not a NixOS desktop manager session")
    if "pkgs.xfce4-terminal" not in admin or "pkgs.firefox" not in admin:
        errors.append("parent account lacks terminal or unrestricted browser")
    if "users.users.${primary}" not in admin or "packages = [" not in admin:
        errors.append("parent tools are not restricted to the parent account")
    if "obunny-parent-terminal.desktop" not in admin or "obunny-parent-settings.desktop" not in admin:
        errors.append("parent drawer entries are missing")
    if "users = [ primary ];" not in admin:
        errors.append("parent drawer entries are not restricted to the parent account")
    if "allowNullPassword" not in read(root, "modules/backend/02-core/06-lock-backend.nix"):
        errors.append("passwordless gtklock unlock is not enabled")
    plymouth = read(root, "modules/backend/05-system/07-plymouth-backend.nix")
    plymouth_theme = root / "modules/backend/05-system/plymouth/_theme.nix"
    plymouth_script = read(root, "modules/backend/05-system/plymouth/obunny.script.in")
    if 'theme = lib.mkForce "obunny";' not in plymouth:
        errors.append("custom Obunny Plymouth theme is not selected")
    if "config.lib.stylix.colors" not in plymouth or "config.stylix.fonts.sansSerif.package" not in plymouth:
        errors.append("Plymouth theme does not follow Stylix colors and font")
    if not plymouth_theme.is_file():
        errors.append("Obunny Plymouth theme derivation is missing")
    if "SetBootProgressFunction" not in plymouth_script or "SetDisplayPasswordFunction" not in plymouth_script:
        errors.append("Plymouth theme lacks boot progress or passphrase prompt")
    auto_backend = read(root, "modules/backend/05-system/10-autoupdate-backend.nix")
    if "obunny-autoupdate-status" not in auto_backend or "Building update" not in auto_backend:
        errors.append("auto-update does not report build progress to Plymouth")
    if "obunny:" not in read(root, "packages/autoupdate.nix"):
        errors.append("auto-update fetch helper does not report progress to Plymouth")
    management = read(root, "modules/02-core/05-management.nix")
    management_backend = read(root, "modules/backend/02-core/05-management-backend.nix")
    if "services.nix-connect.gui.enable = true;" not in management:
        errors.append("nix-connect GUI is not enabled by default")
    if "org.ojuny.NixConnect.desktop" not in management_backend or "parent-nix-connect" not in management_backend:
        errors.append("nix-connect GUI parent drawer entry is missing")
    if "users = [ primary ];" not in management_backend:
        errors.append("nix-connect GUI entry is not restricted to the parent account")

    return errors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default=".")
    args = parser.parse_args()
    root = Path(args.root)
    errors = check(root)
    if errors:
        for error in errors:
            print("feature check: " + error, file=sys.stderr)
        return 1
    print("obunny feature checks ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
