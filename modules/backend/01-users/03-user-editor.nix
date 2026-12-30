{ self, ... }:
{
  flake.modules.nixos.users-user-editor = { ... }: {
    imports = [ ];
  };

  flake.modules.homeManager.users-user-editor = { pkgs, ... }: {
    programs.micro.enable = true;
    home.packages = [ pkgs.xdg-utils ];
  };
}
