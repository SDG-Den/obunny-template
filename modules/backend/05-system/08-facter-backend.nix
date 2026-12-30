{ self, ... }:
{
  flake.modules.nixos.system-facter-backend =
    { config, lib, pkgs, ... }:
    let
      facterFile = ../../facter.json;
      hasFacter = builtins.pathExists facterFile;
    in
    {
      config = {
        hardware.facter.reportPath = lib.mkIf hasFacter facterFile;
        environment.etc."ojuny/hardware-profile".text = config.ojuny.hardware.profile + "\n";
      };
    };
}
