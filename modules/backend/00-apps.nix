{ self, inputs, ... }:
{
  flake.modules.nixos.obunny-apps =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny;
      entry = package: desktop: icon: category: {
        inherit package desktop icon category;
      };

      appCatalog = {
        libreoffice = entry pkgs.libreoffice-qt "libreoffice-startcenter.desktop" "libreoffice" "edit";
        vlc = entry pkgs.vlc "vlc.desktop" "vlc" "view";
        krita = entry pkgs.krita "krita.desktop" "krita" "edit";
        anki = entry pkgs.anki "anki.desktop" "anki" "learn";
        gcompris = entry pkgs.gcompris "gcompris.desktop" "gcompris" "learn";
        tuxpaint = entry pkgs.tuxpaint "tuxpaint.desktop" "tuxpaint" "play";
        supertux = entry pkgs.supertux "supertux.desktop" "supertux" "play";
        inkscape = entry pkgs.inkscape "inkscape.desktop" "inkscape" "edit";
        gimp = entry pkgs.gimp "gimp.desktop" "gimp" "view";
      };

      bundleIds = {
        age6to8 = [ "gcompris" "tuxpaint" "supertux" ];
        age9to11 = [ "gcompris" "tuxpaint" "anki" "krita" ];
        age12to14 = [ "anki" "krita" "inkscape" "gimp" ];
      };

      selectedIds = lib.unique (
        lib.optionals cfg.drawer.apps.media [ "vlc" ]
        ++ lib.optionals cfg.drawer.apps.art [ "krita" ]
        ++ lib.optionals cfg.drawer.apps.reference [ "anki" ]
        ++ lib.optionals cfg.office.enable [ "libreoffice" ]
        ++ lib.optionals cfg.educational.bundles.age6to8.enable bundleIds.age6to8
        ++ lib.optionals cfg.educational.bundles.age9to11.enable bundleIds.age9to11
        ++ lib.optionals cfg.educational.bundles.age12to14.enable bundleIds.age12to14
      );

      staticEntries = lib.listToAttrs (
        map (id: lib.nameValuePair id appCatalog.${id}) selectedIds
      );

      browserEntry =
        if cfg.browser.enable && cfg.drawer.apps.browser then
          {
            browser =
              if cfg.browser.default == "chromium" then
                entry pkgs.chromium "chromium.desktop" "chromium" "tools"
              else
                entry pkgs.firefox-esr "firefox-esr.desktop" "firefox" "tools";
          }
        else
          { };

      visibleEntries = lib.filterAttrs (
        id: _: !(builtins.elem id cfg.drawer.hidden)
      ) cfg.appEntries;
    in
    {
      config = {
        ojuny.obunny.appEntries = staticEntries // browserEntry;
        desktop.obunny.apps = lib.attrValues visibleEntries;
      };
    };
}
