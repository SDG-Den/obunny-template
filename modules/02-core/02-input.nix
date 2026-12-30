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
    { config, ... }:
    {
      config = {
        # @option widget = "text"; label = "Keyboard layout"; group = "Keyboard"; description = "XKB layout used by the desktop session.";
        ojuny.obunny.input.layout = "us";

        # @option widget = "text"; label = "Keyboard variant"; group = "Keyboard"; description = "Optional XKB variant.";
        ojuny.obunny.input.variant = "";

        services.xserver.xkb.layout = config.ojuny.obunny.input.layout;
        services.xserver.xkb.variant = config.ojuny.obunny.input.variant;
      };
    };
}
