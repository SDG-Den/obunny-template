/*
  @menu
  displayname = "Secure Boot";
  icon = "security-high-symbolic";
  order = 90;
  description = "Optional UEFI Secure Boot and boot entries";
  category = "05-System";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-secureboot =
    { ... }:
    {
      imports = [ self.modules.nixos.system-secureboot-backend ];

      config = {
        # @option widget = "secureboot"; label = "Secure Boot";
        boot.lanzaboote.enable = false;

        # @option widget = "switch"; label = "Other systems"; group = "Boot entries";
        ojuny.multiboot.enable = false;

        # @option widget = "switch"; label = "Enable recovery UKI"; group = "Boot entries";
        ojuny.recovery.enable = true;
      };
    };
}
