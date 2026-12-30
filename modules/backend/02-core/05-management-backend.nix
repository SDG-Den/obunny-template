{ self, inputs, ... }:
{
  flake.modules.nixos.system-management-backend =
    { config, lib, ... }:
    {
      imports = [
        inputs.nix-connect.nixosModules.default
        inputs.nix-web-gui.nixosModules.default
        inputs.nix-settings-gui.nixosModules.default
      ];

      config = {
        services.nix-connect.initialAccount = lib.mkDefault config.ojuny.primaryUser;
        services.nix-connect.registration = {
          repository = "path:${config.environment.variables.OJUNY_REPO_PATH}";
          host = config.networking.hostName;
        };

        services.nix-connect.members = lib.mkDefault [ config.ojuny.primaryUser ];

        environment.etc."nix-settings-gui/integration.json".text = builtins.toJSON {
          rebuild_command = "sudo ojuny rebuild";
        };
      };
    };
}
