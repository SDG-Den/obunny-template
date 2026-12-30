/*
  @menu
  displayname = "Input";
  icon = "input-keyboard-symbolic";
  order = 20;
  description = "Keyboard and input layout";
  category = "02-Core";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-input =
    { ... }:
    {
      imports = [ self.modules.nixos.desktop-input-backend ];

      config = {
        # @option widget = "dropdown"; label = "Keyboard layout"; group = "Keyboard"; choices = [ "us" "uk" "de" "fr" "es" "nl" "latam" "dvorak" ];
        services.xserver.xkb.layout = "us";

        # @option widget = "text"; label = "Keyboard variant"; group = "Keyboard"; advanced = true;
        services.xserver.xkb.variant = "";
      };
    };
}
