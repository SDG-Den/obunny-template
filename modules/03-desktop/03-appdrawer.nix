/*
  @menu
  displayname = "App drawer";
  icon = "view-app-grid-symbolic";
  order = 30;
  description = "Applications available in the Obunny session";
  category = "03-Desktop";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-appdrawer =
    { ... }:
    {
      config = {
        # @option widget = "switch"; label = "App drawer"; group = "Drawer";
        desktop.obunny.drawer.enable = true;

        # @option widget = "spin"; label = "Columns"; group = "Drawer"; min = 1; max = 12;
        desktop.obunny.drawer.columns = 6;

        # @option widget = "spin"; label = "Icon size"; group = "Drawer"; min = 32; max = 128; unit = "px";
        desktop.obunny.drawer.iconSize = 64;

        # @option widget = "switch"; label = "GNOME basic apps"; group = "Applications"; description = "Add Nautilus, GNOME Text Editor, Calculator, Evince, Eye of GNOME, Totem and GNOME Music.";
        desktop.obunny.gnomeApps.enable = true;

        # @option widget = "switch"; label = "Browser"; group = "Applications"; description = "Show the browser in the drawer. Disabled by default.";
        ojuny.obunny.drawer.apps.browser = false;

        # @option widget = "switch"; label = "Media player"; group = "Applications";
        ojuny.obunny.drawer.apps.media = true;

        # @option widget = "switch"; label = "Art tools"; group = "Applications";
        ojuny.obunny.drawer.apps.art = false;

        # @option widget = "switch"; label = "Reference tools"; group = "Applications";
        ojuny.obunny.drawer.apps.reference = false;

        # @option widget = "list"; itemType = "string"; label = "Allowed applications"; group = "Applications"; itemLabel = "app id"; addLabel = "Allow app"; description = "Application ids allowed in the drawer in addition to apps enabled by their own toggles. Applications installed on the Applications page only appear when their id is added here.";
        ojuny.obunny.drawer.allow = [ ];
      };
    };
}
