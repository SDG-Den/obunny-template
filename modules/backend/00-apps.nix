{ self, inputs, ... }:
{
  flake.modules.nixos.obunny-apps =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny;
      entry = package: desktop: icon: category: {
        inherit package desktop icon category;
      };

      bundleApps = {
        age6to8 = [
          (entry pkgs.gcompris "gcompris.desktop" "gcompris" "learn")
          (entry pkgs.tuxpaint "tuxpaint.desktop" "tuxpaint" "play")
          (entry pkgs.supertux "supertux.desktop" "supertux" "play")
        ];
        age9to11 = [
          (entry pkgs.gcompris "gcompris.desktop" "gcompris" "learn")
          (entry pkgs.tuxpaint "tuxpaint.desktop" "tuxpaint" "play")
          (entry pkgs.anki "anki.desktop" "anki" "learn")
          (entry pkgs.krita "krita.desktop" "krita" "edit")
        ];
        age12to14 = [
          (entry pkgs.anki "anki.desktop" "anki" "learn")
          (entry pkgs.krita "krita.desktop" "krita" "edit")
          (entry pkgs.inkscape "inkscape.desktop" "inkscape" "edit")
          (entry pkgs.gimp "gimp.desktop" "gimp" "view")
        ];
      };

      enabledBundles = lib.concatLists (
        lib.filter lib.isList [
          (lib.optionals cfg.educational.bundles.age6to8.enable bundleApps.age6to8)
          (lib.optionals cfg.educational.bundles.age9to11.enable bundleApps.age9to11)
          (lib.optionals cfg.educational.bundles.age12to14.enable bundleApps.age12to14)
        ]
      );

      dedupe = entries: builtins.foldl' (
        acc: item:
        if lib.any (existing: existing.desktop == item.desktop) acc then acc else acc ++ [ item ]
      ) [ ] entries;

      browserEntry =
        if cfg.browser.default == "chromium" then
          [ (entry pkgs.chromium "chromium.desktop" "chromium" "tools") ]
        else
          [ (entry pkgs.firefox "firefox.desktop" "firefox" "tools") ];

      officeEntries =
        lib.optionals cfg.office.enable [
          (entry pkgs.libreoffice "libreoffice-startcenter.desktop" "libreoffice" "edit")
        ];

      drawerExtra = lib.concatLists [
        (lib.optionals (cfg.browser.enable && cfg.drawer.apps.browser) browserEntry)
        (lib.optionals cfg.drawer.apps.office officeEntries)
        (lib.optionals cfg.drawer.apps.media [ (entry pkgs.vlc "vlc.desktop" "vlc" "view") ])
        (lib.optionals cfg.drawer.apps.art [ (entry pkgs.krita "krita.desktop" "krita" "edit") ])
        (lib.optionals cfg.drawer.apps.reference [ (entry pkgs.anki "anki.desktop" "anki" "learn") ])
      ];

      terminalPackage = import ../../packages/terminal-sandbox.nix {
        inherit pkgs;
        distribution = cfg.terminal.distribution;
      };

      webappList = lib.mapAttrsToList (id: app: {
        inherit id;
        inherit (app) name url;
      }) (lib.filterAttrs (_: app: app.enable) cfg.webapps);

      webappsPackage = import ../../packages/webapps.nix {
        inherit pkgs;
        webapps = webappList;
        browser = cfg.browser.default;
      };

      webappEntries = map (
        app:
        entry webappsPackage "ojuny-webapp-${app.id}.desktop" "web-browser" "tools"
      ) webappList;

      terminalEntries =
        lib.optionals cfg.terminal.enable [
          (entry terminalPackage "obunny-terminal.desktop" "utilities-terminal" "tools")
        ];

      appEntries = dedupe (
        drawerExtra
        ++ lib.optionals cfg.terminal.enable terminalEntries
        ++ lib.optionals (cfg.flatpak.enable && false) [ ]
        ++ enabledBundles
        ++ webappEntries
      );
    in
    {
      config = {
        desktop.obunny.apps = lib.mkForce appEntries;

        environment.systemPackages =
          lib.optionals cfg.terminal.enable [ pkgs.distrobox ];
      };
    };
}
