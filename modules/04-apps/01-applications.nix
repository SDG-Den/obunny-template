/*
  @menu
  displayname = "Applications";
  icon = "system-software-install-symbolic";
  order = 10;
  description = "Base applications installed system-wide";
  category = "04-Apps";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.applications-applist =
    { pkgs, ... }:
    {
      config = {
        # @option widget = "packages"; label = "Base packages"; group = "Installed applications"; description = "Small command line and utility tools available to every user.";
        environment.systemPackages = with pkgs; [
          wget
          curl
          micro
          jq
          libnotify
          gnome-disk-utility
        ];

        services.udisks2.enable = true;
      };
    };
}
