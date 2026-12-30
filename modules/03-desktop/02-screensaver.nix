/*
  @menu
  displayname = "Screensaver";
  icon = "preferences-desktop-screensaver-symbolic";
  order = 20;
  description = "Idle lock and screensaver";
  category = "03-Desktop";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-screensaver =
    { ... }:
    {
      imports = [ self.modules.nixos.desktop-screensaver-backend ];

      config = {
        # @option widget = "switch"; label = "Lock when idle"; group = "Screensaver"; description = "Run the idle lock helper in the session.";
        ojuny.obunny.screensaver.enable = true;

        # @option widget = "spin"; label = "Idle minutes"; group = "Screensaver"; min = 1; max = 120; unit = "min";
        ojuny.obunny.screensaver.idleMinutes = 10;
      };
    };
}
