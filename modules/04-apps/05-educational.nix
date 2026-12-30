/*
  @menu
  displayname = "Educational apps";
  icon = "applications-science-symbolic";
  order = 50;
  description = "Age-band application bundles for ages 6 to 14";
  category = "04-Apps";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.applications-educational =
    { ... }:
    {
      config = {
        # @option widget = "switch"; label = "Age 6 to 8 bundle"; group = "Bundles"; description = "GCompris, Tux Paint and SuperTux. Enabled apps are added to the drawer automatically.";
        ojuny.obunny.educational.bundles.age6to8.enable = true;

        # @option widget = "switch"; label = "Age 9 to 11 bundle"; group = "Bundles"; description = "GCompris, Tux Paint, Anki and Krita. Enabled apps are added to the drawer automatically.";
        ojuny.obunny.educational.bundles.age9to11.enable = false;

        # @option widget = "switch"; label = "Age 12 to 14 bundle"; group = "Bundles"; description = "Anki, Krita, Inkscape and GIMP. Enabled apps are added to the drawer automatically.";
        ojuny.obunny.educational.bundles.age12to14.enable = false;
      };
    };
}
