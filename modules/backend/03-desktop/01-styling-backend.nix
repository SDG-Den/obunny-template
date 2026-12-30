{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-style-theme-backend =
    { config, lib, ... }:
    let
      schemePath = "${inputs.nix-settings-gui.inputs.tinted-theming}/base16/${config.ojuny.obunny.style.palette}.yaml";
    in
    {
      options.ojuny.obunny.style.palette = lib.mkOption {
        type = lib.types.str;
        default = "cupcake";
        description = "Base16 scheme name from the tinted-theming schemes pinned by Stylix.";
      };

      config = lib.mkIf config.desktop.obunny.stylix.enable {
        stylix.base16Scheme = schemePath;
        assertions = [
          {
            assertion = builtins.pathExists schemePath;
            message = "ojuny.obunny.style.palette: unknown base16 scheme '${config.ojuny.obunny.style.palette}'";
          }
        ];
      };
    };
}
