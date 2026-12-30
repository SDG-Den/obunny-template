{ self, ... }:
{
  flake.modules.nixos.system-configuration-backend =
    { config, lib, pkgs, ... }:
    {
      config = {
        programs.zsh.enable = true;

        boot.kernelPackages =
          if config.ojuny.kernel == "latest" then
            lib.mkOverride 99 pkgs.linuxPackages_latest
          else if config.ojuny.kernel == "facter" then
            lib.mkDefault pkgs.linuxPackages
          else
            lib.mkOverride 99 pkgs.linuxPackages;

        services.automatic-timezoned.enable = config.ojuny.time.auto;
        services.geoclue2.enable = config.ojuny.time.auto;

        system.nixos.distroName = "Obunny";
        system.nixos.distroId = "obunny";

        environment.variables.OJUNY_FLAKE = "path:${config.environment.variables.OJUNY_REPO_PATH}";
        environment.etc."ojuny/flake-source".text = "${self.outPath}\n";
      };
    };
}
