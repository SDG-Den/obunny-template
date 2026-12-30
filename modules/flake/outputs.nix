{ inputs, self, ... }:
{
  flake = {
    nixosModules.default = inputs.obunny-desktop.nixosModules.default;

    deploy.nodes = builtins.mapAttrs (name: configuration: {
      hostname = name;
      sshUser = "root";
      profiles.system = {
        user = "root";
        path = inputs.deploy-rs.lib.${configuration.pkgs.stdenv.hostPlatform.system}.activate.nixos configuration;
      };
    }) (builtins.removeAttrs self.nixosConfigurations [ "fixture" ]);
  };
}
