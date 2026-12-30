{ self, ... }:
{
  flake.modules.nixos.system-configuration-backend =
    { config, lib, pkgs, ... }:
    {
      config = {
        programs.zsh.enable = true;

        boot.kernelPackages =
          if config.ojuny.kernel == "latest" then
            pkgs.linuxPackages_latest
          else if config.ojuny.kernel == "zen" then
            pkgs.linuxPackages_zen
          else
            pkgs.linuxPackages;
      };
    };
}
