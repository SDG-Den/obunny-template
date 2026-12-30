/*
  @menu
  displayname = "Admin desktop";
  icon = "preferences-system-windows-symbolic";
  order = 40;
  description = "Parent XFCE session and parent account tools";
  category = "03-Desktop";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-admin-desktop =
    { ... }:
    {
      imports = [ self.modules.nixos.desktop-admin-desktop-backend ];

      config = {
        # @option widget = "switch"; label = "Admin XFCE session"; group = "Admin desktop"; description = "Add an XFCE session locked to the admin group. Disabled by default.";
        ojuny.obunny.adminDesktop.enable = false;

        # @option widget = "text"; label = "Allowed group"; group = "Admin desktop"; visibleWhen.path = "ojuny.obunny.adminDesktop.enable"; visibleWhen.equals = true;
        ojuny.obunny.adminDesktop.group = "wheel";

        # @option widget = "switch"; label = "Install nix-settings-gui"; group = "Admin desktop"; description = "Install the desktop settings GUI for the parent account. Enabled by default.";
        ojuny.obunny.adminDesktop.nixSettingsGui = true;
      };
    };
}
