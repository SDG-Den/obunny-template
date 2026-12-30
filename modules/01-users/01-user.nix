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
        # @option widget = "users"; label = "Accounts"; homeManager = true; description = "Parent and child accounts. The parent is the primary account. The child account is not in wheel and logs in without a password.";
        users.users = {
          parent = {
            isNormalUser = true;
            uid = 1000;
            description = "Parent account";
            extraGroups = [
              "networkmanager"
              "wheel"
              "video"
              "input"
              "audio"
            ];
            hashedPassword = "$y$j9T$E8EmnxzkCLsphRMZbqKW/1$estItGAST4R1l5OTZaSUJLWUYvlAEGVLRTGar5d0osC";
            openssh.authorizedKeys.keys = [ ];
            shell = pkgs.zsh;
          };

          child = {
            isNormalUser = true;
            uid = 1001;
            description = "Child account";
            extraGroups = [
              "networkmanager"
              "video"
              "input"
              "audio"
            ];
            hashedPassword = "";
            openssh.authorizedKeys.keys = [ ];
            shell = pkgs.zsh;
          };
        };

        ojuny.primaryUser = "parent";
        ojuny.childUser = "child";

        # @option widget = "switch"; label = "Log the child in automatically"; group = "Login"; description = "Log the child account in automatically. Turning this off leaves the passwordless child account selectable at the greeter.";
        ojuny.childAutoLogin = true;

        home-manager.users = {
          parent = {
            home.stateVersion = "26.11";
          };
          child = {
            home.stateVersion = "26.11";
          };
        };
      };
    };
}
