/*
  @menu
  displayname = "Users";
  icon = "avatar-default-symbolic";
  order = 10;
  description = "Parent and child accounts";
  category = "01-Users";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.users =
    { pkgs, ... }:
    {
      imports = [ inputs.home-manager.nixosModules.home-manager ];

      config = {
        # @option widget = "users"; label = "Accounts"; homeManager = true; description = "Parent and child accounts. The child account is not in wheel and logs in without a password.";
        users.users = {
          den = {
            isNormalUser = true;
            uid = 1000;
            description = "den";
            extraGroups = [ "networkmanager" "wheel" "video" "input" "audio" ];
            hashedPassword = "$y$j9T$Lf8UTxv/.vQCL5mZktDsE/$LIGB35YacgTIfprUYC5zO6DSTKIOLMvUE7/I3ujrupC";
            openssh.authorizedKeys.keys = [ ];

          };

          child = {
            isNormalUser = true;
            uid = 1001;
            description = "Child account";
            extraGroups = [ "networkmanager" "video" "input" "audio" ];
            hashedPassword = "";
            openssh.authorizedKeys.keys = [ ];
            shell = pkgs.zsh;
          };
        };

        ojuny.primaryUser = "den";
        ojuny.childUser = "child";

      home-manager.users = {
        den = {
          home.stateVersion = "26.11";
        };
        child = {
          home.stateVersion = "26.11";
        };
      };
      };
    };
}
