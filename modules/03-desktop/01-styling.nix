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
      imports = [ self.modules.nixos.desktop-style-theme-backend ];

      config = {
        # @option widget = "switch"; label = "Obunny theme"; group = "Theme"; description = "Apply the Obunny Stylix defaults for palette, fonts and icons.";
        desktop.obunny.stylix.enable = true;

        # @option widget = "theme"; label = "Color palette"; group = "Theme"; visibleWhen.path = "desktop.obunny.stylix.enable"; visibleWhen.equals = true;
        ojuny.obunny.style.palette = "cupcake";

        # @option widget = "dropdown"; label = "Polarity"; group = "Theme"; choices = [ "light" "dark" ]; visibleWhen.path = "desktop.obunny.stylix.enable"; visibleWhen.equals = true;
        stylix.polarity = "light";

        # @option widget = "switch"; label = "Bottom bar"; group = "Session";
        desktop.obunny.waybar.enable = true;

        # @option widget = "switch"; label = "Notifications"; group = "Session";
        desktop.obunny.notifications.enable = true;
      };
    };
}
