/*
  @menu
  displayname = "Git";
  icon = "folder-git-symbolic";
  order = 30;
  description = "Git defaults";
  category = "02-Core";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-git =
    { ... }:
    {
      config = {
        # @option widget = "switch"; label = "Enable git"; group = "Git";
        programs.git.enable = true;

        # @option widget = "text"; label = "Default branch"; group = "Git";
        programs.git.config.init.defaultBranch = "main";
      };
    };
}
