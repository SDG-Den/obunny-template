{ self, ... }:
{
  flake.modules.nixos.applications-terminal-sandbox-backend =
    { config, lib, pkgs, ... }:
    {
      config = lib.mkIf config.ojuny.obunny.terminal.enable {
        environment.systemPackages = [ pkgs.distrobox ];
      };
    };
}
