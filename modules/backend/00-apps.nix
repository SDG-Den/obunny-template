{ self, inputs, ... }:
{
  flake.modules.nixos.obunny-apps =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny;
      entry = package: desktop: icon: category: {
        inherit package desktop icon category;
      };

      mkDesktop = name: desktopName: exec: icon: categories:
        pkgs.makeDesktopItem {
          inherit name desktopName exec icon categories;
          terminal = false;
          type = "Application";
        };

      wifiPackage = pkgs.symlinkJoin {
        name = "obunny-wifi";
        paths = [
          pkgs.networkmanagerapplet
          (mkDesktop "obunny-wifi" "Wi-Fi" "${pkgs.networkmanagerapplet}/bin/nm-connection-editor"
            "network-wireless-symbolic"
            [ "Network" "Settings" ])
        ];
      };

      bluetoothPackage = pkgs.runCommand "obunny-bluetooth" { } ''
        mkdir -p "$out/share/applications"
        cp ${mkDesktop "obunny-bluetooth" "Bluetooth" "${pkgs.blueman}/bin/blueman-manager"
          "bluetooth-symbolic"
          [ "Settings" "System" ]}/share/applications/obunny-bluetooth.desktop "$out/share/applications/"
        if [ -d ${pkgs.blueman}/share/icons ]; then
          ln -s ${pkgs.blueman}/share/icons "$out/share/icons"
        fi
      '';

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
        wifi = entry wifiPackage "obunny-wifi.desktop" "network-wireless-symbolic" "tools";
        bluetooth = entry bluetoothPackage "obunny-bluetooth.desktop" "bluetooth-symbolic" "tools";
      };

      baseCatalog = {
        gnome-disk-utility = entry pkgs.gnome-disk-utility "org.gnome.DiskUtility.desktop" "org.gnome.DiskUtility" "tools";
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
        ++ lib.optional (config.networking.networkmanager.enable or false) "wifi"
        ++ lib.optional ((config.hardware.bluetooth.enable or false) && (config.services.blueman.enable or false)) "bluetooth"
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
        id: _: builtins.elem id cfg.drawer.allow
      ) cfg.appEntries;
    in
    {
      config = {
        ojuny.obunny.appEntries = staticEntries // baseCatalog // browserEntry;
        ojuny.obunny.drawer.allow = selectedIds
          ++ lib.optional (cfg.browser.enable && cfg.drawer.apps.browser) "browser";
        desktop.obunny.apps = lib.attrValues visibleEntries;
      };
    };
}
