{ self, inputs, ... }:
{
  flake.modules.nixos.system-management-backend =
    { config, lib, ... }:
    let
      primary = config.ojuny.primaryUser;
      repoPath =
        if lib.hasPrefix "/" config.ojuny.repoPath then
          config.ojuny.repoPath
        else
          "/home/${primary}/${config.ojuny.repoPath}";
    in
    {
      imports = [
        inputs.nix-connect.nixosModules.default
        inputs.nix-web-gui.nixosModules.default
      ];

      config = {
        services.nix-connect.initialAccount = lib.mkDefault config.ojuny.primaryUser;
        services.nix-connect.registration = {
          repository =
            if config.ojuny.management.repositoryUrl != "" then
              config.ojuny.management.repositoryUrl
            else
              "path:${repoPath}";
          host = config.networking.hostName;
        };

        services.nix-web-gui.listenAddress =
          if config.services.nix-web-gui.allowRemote then "0.0.0.0" else "127.0.0.1";
        services.nix-web-gui.openFirewall = config.services.nix-web-gui.allowRemote;
        services.nix-web-gui.flakePath = repoPath;
        services.nix-web-gui.withOjunyWidgets = false;

        ojuny.obunny.appEntries = lib.optionalAttrs (
          config.services.nix-connect.enable && config.services.nix-connect.gui.enable
        ) {
          parent-nix-connect = {
            package = config.services.nix-connect.guiPackage;
            desktop = "org.ojuny.NixConnect.desktop";
            icon = "network-wired";
            category = "tools";
            users = [ primary ];
          };
        };

        ojuny.obunny.drawer.allow = lib.optional (
          config.services.nix-connect.enable && config.services.nix-connect.gui.enable
        ) "parent-nix-connect";
      };
    };
}
