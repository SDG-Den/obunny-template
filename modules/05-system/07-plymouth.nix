/*
  @menu
  displayname = "Plymouth";
  icon = "preferences-desktop-theme-symbolic";
  order = 70;
  description = "Boot splash";
  category = "05-System";
  hidden = true;
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-plymouth =
    { ... }:
    {
      imports = [ self.modules.nixos.system-plymouth-backend ];

      config = {
        # @option widget = "switch"; label = "Plymouth"; group = "Plymouth";
        ojuny.plymouth.enable = true;
      };
    };
}
