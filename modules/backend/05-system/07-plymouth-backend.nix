{ self, ... }:
{
  flake.modules.nixos.system-plymouth-backend =
    { config, lib, pkgs, ... }:
    let
      theme = pkgs.callPackage ./plymouth/_theme.nix {
        background = config.lib.stylix.colors.base00;
        raised = config.lib.stylix.colors.base01;
        surface = config.lib.stylix.colors.base02;
        ink = config.lib.stylix.colors.base07;
        accent = config.lib.stylix.colors.base0D;
        fontPackage = config.stylix.fonts.sansSerif.package;
      };
    in
    {
      options.ojuny.plymouth.enable = lib.mkEnableOption "the Plymouth boot splash";

      config = lib.mkIf config.ojuny.plymouth.enable {
        boot.plymouth = {
          enable = true;
          theme = lib.mkForce "obunny";
          themePackages = lib.mkForce [ theme ];
        };
      };
    };
}
