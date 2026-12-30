/*
  @menu
  displayname = "Power";
  icon = "preferences-system-power-symbolic";
  order = 50;
  description = "Lid behaviour and power management";
  category = "05-System";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-power =
    { ... }:
    {
      imports = [ self.modules.nixos.system-power-backend ];

      config = {
        # @option widget = "dropdown"; label = "When the lid closes"; group = "Lid"; choices = [ "suspend" "ignore" "clamshell" ]; description = "Suspend, never suspend, or ignore when docked.";
        ojuny.power.lidPolicy = "suspend";

        # @option widget = "switch"; label = "Power daemon"; group = "Battery";
        services.upower.enable = true;
      };
    };
}
