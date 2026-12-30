/*
  @menu
  displayname = "Graphics";
  icon = "hardware-driver-symbolic";
  order = 40;
  description = "Graphics drivers and hardware acceleration";
  category = "05-System";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-graphics =
    { ... }:
    {
      imports = [ self.modules.nixos.system-graphics-backend ];

      config = {
        # @option widget = "dropdown"; label = "GPU vendor"; group = "Graphics"; choices = [ "auto" "intel" "amd" "nvidia" "generic" "none" ];
        ojuny.gpu = "auto";

        # @option widget = "switch"; label = "Graphics acceleration"; group = "Graphics";
        hardware.graphics.enable = true;

        # @option widget = "switch"; label = "32-bit graphics"; group = "Graphics";
        hardware.graphics.enable32Bit = false;

        # @option widget = "switch"; label = "Redistributable firmware"; group = "Graphics";
        hardware.enableRedistributableFirmware = true;
      };
    };
}
