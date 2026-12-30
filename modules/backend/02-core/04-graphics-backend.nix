{ self, ... }:
{
  flake.modules.nixos.system-graphics-backend =
    { config, lib, pkgs, ... }:
    {
      config = {
        hardware.graphics.enable = lib.mkDefault true;
        hardware.enableRedistributableFirmware = lib.mkDefault true;

        services.xserver.videoDrivers = lib.mkIf (config.ojuny.gpu == "nvidia") [ "nvidia" ];
      };
    };
}
