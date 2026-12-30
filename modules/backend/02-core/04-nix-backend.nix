{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-nix-backend =
    { config, lib, ... }:
    {
      imports = [ inputs.nix-cache-discovery.nixosModules.default ];

      config = {
        nix.settings.trusted-users = [ "@wheel" ];
        nix.settings.experimental-features = [
          "nix-command"
          "flakes"
        ];
        nix.settings.max-jobs = "auto";
        nix.settings.cores = 0;
        nix.settings.sandbox = true;
        nix.settings.auto-optimise-store = true;
        nix.gc.dates = [ "weekly" ];
        nix.gc.options = "--delete-older-than 30d";
      };
    };
}
