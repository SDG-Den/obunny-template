/*
  @menu
  displayname = "Auto update";
  icon = "software-update-available-symbolic";
  order = 100;
  description = "Pull and apply the remote flake at boot";
  category = "05-System";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-autoupdate =
    { ... }:
    {
      imports = [ self.modules.nixos.system-autoupdate-backend ];

      config = {
        # @option widget = "switch"; label = "Update on boot"; group = "Auto update"; description = "Pull the remote branch and rebuild-switch before the session starts. Failures do not block boot.";
        ojuny.autoupdate.enable = true;

        # @option widget = "text"; label = "Remote"; group = "Auto update"; advanced = true; visibleWhen.path = "ojuny.autoupdate.enable"; visibleWhen.equals = true;
        ojuny.autoupdate.remote = "origin";

        # @option widget = "text"; label = "Branch"; group = "Auto update"; advanced = true; visibleWhen.path = "ojuny.autoupdate.enable"; visibleWhen.equals = true; description = "Branch to apply. Empty uses the checkout's current branch.";
        ojuny.autoupdate.branch = "";
      };
    };
}
