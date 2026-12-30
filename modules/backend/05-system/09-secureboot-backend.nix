{ self, inputs, ... }:
{
  flake.modules.nixos.system-secureboot-backend =
    { config, lib, pkgs, ... }:
    {
      imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

      options.ojuny = {
        multiboot.enable = lib.mkEnableOption "the rEFInd multiboot helper";
        recovery.enable = lib.mkEnableOption "the recovery UKI";
      };

      config = {
        boot.lanzaboote.enable = lib.mkDefault false;
        boot.lanzaboote.pkiBundle = "/var/lib/sbctl";
        environment.systemPackages = [ pkgs.sbctl ];
        boot.loader.systemd-boot.enable = lib.mkIf config.boot.lanzaboote.enable (lib.mkForce false);
        boot.loader.grub.enable = lib.mkIf config.boot.lanzaboote.enable (lib.mkForce false);

        systemd.services.ojuny-bootorder = lib.mkIf config.ojuny.recovery.enable {
          description = "Keep the Obunny boot entries first";
          wantedBy = [ "multi-user.target" ];
          after = [ "local-fs.target" ];
          unitConfig.ConditionPathExists = "/sys/firmware/efi";
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = "${self.packages.${pkgs.stdenv.hostPlatform.system}.ojuny-bootorder}/bin/ojuny-bootorder";
          };
        };

        assertions = [
          {
            assertion = !(config.boot.lanzaboote.enable && config.boot.loader.grub.enable);
            message = "Secure Boot requires UEFI firmware and systemd-boot, but this install uses GRUB.";
          }
        ];
      };
    };
}
