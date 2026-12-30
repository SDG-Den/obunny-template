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
        # @option widget = "switch"; label = "Enable Flatpak"; group = "Flatpak"; description = "Install declarative system Flatpak applications without a Flatpak store or management surface in the child session.";
        ojuny.obunny.flatpak.enable = false;

        # @option widget = "table-attrset"; label = "Applications"; group = "Flatpak"; columns = [ "enable" "name" "icon" "category" ]; columnTypes = [ "bool" "str" "str" "str" ]; keyEditable = true; visibleWhen.path = "ojuny.obunny.flatpak.enable"; visibleWhen.equals = true;
        ojuny.obunny.flatpak.apps = { };
      };
    };
}
