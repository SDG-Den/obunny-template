/*
  @menu
  displayname = "Nix";
  icon = "package-x-generic-symbolic";
  order = 40;
  description = "Nix daemon and store settings";
  category = "02-Core";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-nix =
    { ... }:
    {
      config = {
        # @option widget = "switch"; label = "Allow unfree packages"; group = "Packages";
        nixpkgs.config.allowUnfree = true;

        # @option widget = "list"; label = "Trusted users"; group = "Access";
        nix.settings.trusted-users = [ "@wheel" ];

        # @option widget = "list"; label = "Experimental features"; group = "Features";
        nix.settings.experimental-features = [
          "nix-command"
          "flakes"
        ];

        # @option widget = "dropdown"; label = "Max build jobs"; group = "Build"; choices = [ "auto" "1" "2" "4" "8" "16" "32" ];
        nix.settings.max-jobs = "auto";

        # @option widget = "spin"; label = "Cores per job"; group = "Build"; min = 0; max = 128;
        nix.settings.cores = 0;

        # @option widget = "switch"; label = "Sandbox builds"; group = "Build";
        nix.settings.sandbox = true;

        # @option widget = "switch"; label = "Auto-optimise store"; group = "Store";
        nix.settings.auto-optimise-store = true;

        # @option widget = "switch"; label = "Automatic garbage collection"; group = "Garbage collection";
        nix.gc.automatic = true;

        # @option widget = "list"; label = "Garbage collection schedule"; group = "Garbage collection"; visibleWhen.path = "nix.gc.automatic"; visibleWhen.equals = true;
        nix.gc.dates = [ "weekly" ];

        # @option widget = "text"; label = "Garbage collection options"; group = "Garbage collection"; visibleWhen.path = "nix.gc.automatic"; visibleWhen.equals = true;
        nix.gc.options = "--delete-older-than 30d";
      };
    };
}
