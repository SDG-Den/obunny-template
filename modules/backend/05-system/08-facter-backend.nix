{ self, ... }:
{
  flake.modules.nixos.system-facter-backend =
    { config, ... }:
    {
      config = {
        environment.etc."ojuny/hardware-profile".text = config.ojuny.hardware.profile + "\n";
      };
    };
}
