/*
  @menu
  displayname = "Lock screen";
  icon = "system-lock-screen-symbolic";
  order = 60;
  description = "Session lock screen and power menu";
  category = "05-System";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-lock =
    { ... }:
    {
      imports = [ self.modules.nixos.system-lock-backend ];

      config = {
        # @option widget = "switch"; label = "Lock screen"; group = "Lock";
        desktop.obunny.lock.enable = true;

        # @option widget = "switch"; label = "Power menu"; group = "Session helpers";
        desktop.obunny.powerMenu.enable = true;

        # @option widget = "switch"; label = "Screenshots"; group = "Session helpers";
        desktop.obunny.screenshot.enable = true;

        # @option widget = "switch"; label = "Clipboard history"; group = "Session helpers";
        desktop.obunny.clipboard.enable = true;

        # @option widget = "switch"; label = "On-screen keyboard"; group = "Session helpers";
        desktop.obunny.osk.enable = true;
      };
    };
}
