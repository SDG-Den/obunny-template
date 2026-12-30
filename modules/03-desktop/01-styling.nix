/*
  @menu
  displayname = "Styling";
  icon = "applications-graphics-symbolic";
  order = 10;
  description = "Obunny theme, bar and notifications";
  category = "03-Desktop";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-style-theme =
    { ... }:
    {
      config = {
        # @option widget = "switch"; label = "Obunny theme"; group = "Theme"; description = "Apply the Obunny Stylix palette, fonts and icons.";
        desktop.obunny.stylix.enable = true;

        # @option widget = "switch"; label = "Bottom bar"; group = "Session"; description = "Start the Obunny bottom bar.";
        desktop.obunny.waybar.enable = true;

        # @option widget = "switch"; label = "Notifications"; group = "Session"; description = "Start SwayNotificationCenter and the notification button.";
        desktop.obunny.notifications.enable = true;
      };
    };
}
