/*
  @menu
  displayname = "Display";
  icon = "preferences-desktop-display-symbolic";
  order = 10;
  description = "Display and rotation";
  category = "02-Core";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-display =
    { ... }:
    {
      config = {
        # @option widget = "switch"; label = "Auto rotation"; group = "Rotation"; description = "Use the accelerometer and wlr-randr for automatic rotation when available.";
        desktop.obunny.rotation.enable = true;

        # @option widget = "list"; label = "Outputs"; group = "Rotation"; itemLabel = "output"; addLabel = "Add output"; description = "Output names for rotation. Empty detects outputs automatically.";
        desktop.obunny.rotation.outputs = [ ];
      };
    };
}
