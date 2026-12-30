{ self, inputs, ... }:
{
  flake.modules.nixos.system-management-backend =
    { config, lib, ... }:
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
              "path:${config.environment.variables.OJUNY_REPO_PATH}";
          host = config.networking.hostName;
        };

        services.nix-web-gui.listenAddress =
          if config.services.nix-web-gui.allowRemote then "0.0.0.0" else "127.0.0.1";
        services.nix-web-gui.openFirewall = config.services.nix-web-gui.allowRemote;
        services.nix-web-gui.flakePath = config.environment.variables.OJUNY_REPO_PATH;
        services.nix-web-gui.withOjunyWidgets = false;
      };
    };
}
