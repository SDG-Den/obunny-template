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
    { pkgs, ... }:
    {
      imports = [ self.modules.nixos.desktop-style-theme-backend ];

      config = {
        # @option widget = "theme"; label = "Color palette"; group = "Theme";
        ojuny.obunny.style.palette = "cupcake";

        # @option widget = "dropdown"; label = "Polarity"; group = "Theme"; choices = [ "light" "dark" ];
        stylix.polarity = "light";

        # @option widget = "font"; label = "Font"; group = "Theme"; packageOption = "stylix.fonts.sansSerif.package";
        stylix.fonts.sansSerif.name = "Nunito";

        # @option widget = "package"; label = "Font package"; group = "Theme"; hidden = true;
        stylix.fonts.sansSerif.package = pkgs.nunito;

        # @option widget = "switch"; label = "Bottom bar"; group = "Session";
        desktop.obunny.waybar.enable = true;

        # @option widget = "switch"; label = "Notifications"; group = "Session";
        desktop.obunny.notifications.enable = true;
      };
    };
}
