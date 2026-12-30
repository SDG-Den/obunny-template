/*
  @menu
  displayname = "Flatpak";
  icon = "package-x-generic-symbolic";
  order = 40;
  description = "Declarative Flatpak applications";
  category = "04-Apps";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.applications-flatpak =
    { ... }:
    {
      imports = [ self.modules.nixos.applications-flatpak-backend ];

      config = {
        # @option widget = "switch"; label = "Enable Flatpak"; group = "Flatpak"; description = "Install declarative Flatpak refs system-wide without exposing Flatpak management to the child session.";
        ojuny.obunny.flatpak.enable = false;

        # @option widget = "list"; label = "Applications"; group = "Flatpak"; itemLabel = "ref"; addLabel = "Add Flatpak ref"; visibleWhen.path = "ojuny.obunny.flatpak.enable"; visibleWhen.equals = true;
        ojuny.obunny.flatpak.apps = [ ];
      };
    };
}
