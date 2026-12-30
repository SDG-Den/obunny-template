/*
  @menu
  displayname = "Screensaver";
  icon = "preferences-desktop-screensaver-symbolic";
  order = 20;
  description = "Idle lock";
  category = "03-Desktop";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-screensaver =
    { ... }:
    {
      config = {
        # @option widget = "switch"; label = "Lock when idle"; group = "Screensaver"; description = "Start swayidle in the Obunny session and run the lock screen after the idle timeout.";
        desktop.obunny.idleLock.enable = true;

        # @option widget = "spin"; label = "Idle minutes"; group = "Screensaver"; min = 1; max = 120; unit = "min"; visibleWhen.path = "desktop.obunny.idleLock.enable"; visibleWhen.equals = true;
        desktop.obunny.idleLock.timeoutMinutes = 10;
      };
    };
}
