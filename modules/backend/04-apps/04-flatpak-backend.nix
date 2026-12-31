{ self, inputs, ... }:
{
  flake.modules.nixos.applications-flatpak-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny.flatpak;
      enabled = lib.filterAttrs (_: app: app.enable) cfg.apps;

      mkEntry = id: app:
        let
          desktopItem = pkgs.makeDesktopItem {
            name = "flatpak-${id}";
            desktopName = app.name;
            exec = "${pkgs.flatpak}/bin/flatpak run --system ${app.appId}";
            icon = app.icon;
            categories = [ "Utility" ];
            terminal = false;
            type = "Application";
          };
        in
        {
          package = desktopItem;
          desktop = "flatpak-${id}.desktop";
          icon = app.icon;
          category = app.category;
        };
    in
    {
      imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

      config = lib.mkIf cfg.enable {
        services.flatpak.enable = true;
        xdg.portal.enable = true;
        services.flatpak.packages = lib.mapAttrsToList (
          id: _: {
            appId = id;
            origin = "flathub";
          }
        ) enabled;
        services.flatpak.uninstallUnmanaged = true;
        services.flatpak.update.auto = {
          enable = true;
          onCalendar = "weekly";
        };

        ojuny.obunny.appEntries = lib.mapAttrs' (
          id: app: lib.nameValuePair "flatpak-${id}" (mkEntry id app)
        ) enabled;

        ojuny.obunny.drawer.allow = map (id: "flatpak-${id}") (lib.attrNames enabled);
      };
    };
}
