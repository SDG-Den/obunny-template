{ self, inputs, ... }:
{
  flake.modules.nixos.system-secureboot-backend =
    { config, lib, pkgs, ... }:
    let
      bootMountPoint =
        if config.boot.loader.systemd-boot.xbootldrMountPoint != null then
          config.boot.loader.systemd-boot.xbootldrMountPoint
        else
          config.boot.loader.efi.efiSysMountPoint;

      cleanup = pkgs.writeShellApplication {
        name = "ojuny-lanzaboote-cleanup";
        runtimeInputs = [ pkgs.coreutils ];
        text = builtins.readFile ./lanzaboote-cleanup.sh;
      };
    in
    {
      config = {
        assertions = [
          {
            assertion = !(config.boot.lanzaboote.enable && config.boot.loader.grub.device != "");
            message = "Secure Boot requires UEFI firmware and systemd-boot, but this install uses GRUB.";
          }
        ];

        systemd.services.ojuny-lanzaboote-cleanup = lib.mkIf (!config.boot.lanzaboote.enable) {
          description = "Remove stale Lanzaboote boot payloads";
          wantedBy = [ "multi-user.target" ];
          after = [ "local-fs.target" ];
          before = [ "shutdown.target" ];
          unitConfig = {
            ConditionPathExists = "/sys/firmware/efi";
            ConditionPathIsMountPoint = bootMountPoint;
          };
          environment.OJUNY_BOOT_MOUNT = bootMountPoint;
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = "${cleanup}/bin/ojuny-lanzaboote-cleanup";
          };
        };
      };
    };
}
