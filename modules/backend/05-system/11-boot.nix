{ self, inputs, ... }:
{
  flake.modules.nixos.system-recovery-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.recovery;
      bootMountPoint =
        if config.boot.loader.systemd-boot.xbootldrMountPoint != null then
          config.boot.loader.systemd-boot.xbootldrMountPoint
        else
          config.boot.loader.efi.efiSysMountPoint;
      recoveryDir = "${bootMountPoint}/EFI/ojuny/recovery";
      recoveryFile = "${recoveryDir}/ojuny-recovery.efi";
      manifest = "/var/lib/ojuny/recovery.json";
      pkiBundle =
        if config.boot.lanzaboote.pkiBundle == null then "/var/lib/sbctl" else toString config.boot.lanzaboote.pkiBundle;
      ukify = import ../../../packages/ukify.nix { inherit pkgs; };

      installScript = pkgs.writeShellApplication {
        name = "ojuny-recovery";
        runtimeInputs = [ pkgs.coreutils pkgs.sbctl pkgs.systemd pkgs.jq ];
        text = builtins.readFile ./recovery-install.sh;
      };
      cleanupScript = pkgs.writeShellApplication {
        name = "ojuny-recovery-cleanup";
        runtimeInputs = [ pkgs.coreutils ];
        text = builtins.readFile ./recovery-cleanup.sh;
      };
    in
    {
      options.ojuny.recovery.enable = lib.mkEnableOption "the recovery UKI";

      config = lib.mkMerge [
        (lib.mkIf cfg.enable {
          systemd.services.ojuny-recovery = {
            description = "Install the Obunny recovery UKI";
            wantedBy = [ "multi-user.target" ];
            after = [ "local-fs.target" ];
            before = [ "shutdown.target" ];
            unitConfig = {
              ConditionPathExists = "/sys/firmware/efi";
              ConditionPathIsMountPoint = bootMountPoint;
            };
            environment = {
              OJUNY_RECOVERY_DIR = recoveryDir;
              OJUNY_RECOVERY_FILE = recoveryFile;
              OJUNY_MANIFEST = manifest;
              OJUNY_PKI_BUNDLE = pkiBundle;
              OJUNY_UKIFY = "${ukify}/bin/ojuny-ukify";
            };
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
              ExecStart = "${installScript}/bin/ojuny-recovery";
            };
          };

          system.activationScripts.ojuny-recovery = {
            deps = [ "specialfs" ];
            text = ''
              if [ -d /sys/firmware/efi ]; then
                OJUNY_RECOVERY_DIR=${lib.escapeShellArg recoveryDir} \
                OJUNY_RECOVERY_FILE=${lib.escapeShellArg recoveryFile} \
                OJUNY_MANIFEST=${lib.escapeShellArg manifest} \
                OJUNY_PKI_BUNDLE=${lib.escapeShellArg pkiBundle} \
                OJUNY_UKIFY=${lib.escapeShellArg "${ukify}/bin/ojuny-ukify"} \
                ${installScript}/bin/ojuny-recovery || true
              fi
            '';
          };
        })
        (lib.mkIf (!cfg.enable) {
          systemd.services.ojuny-recovery-cleanup = {
            description = "Remove the Obunny recovery UKI";
            wantedBy = [ "multi-user.target" ];
            after = [ "local-fs.target" ];
            before = [ "shutdown.target" ];
            unitConfig = {
              ConditionPathExists = "/sys/firmware/efi";
              ConditionPathIsMountPoint = bootMountPoint;
            };
            environment = {
              OJUNY_RECOVERY_DIR = recoveryDir;
              OJUNY_MANIFEST = manifest;
            };
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
              ExecStart = "${cleanupScript}/bin/ojuny-recovery-cleanup";
            };
          };
        })
      ];
    };

  flake.modules.nixos.system-multiboot-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.multiboot;
      platform = pkgs.stdenv.hostPlatform.system;
      refindPackage = inputs.refind-nix.packages.${platform}.refind;
      bootMountPoint =
        if config.boot.loader.systemd-boot.xbootldrMountPoint != null then
          config.boot.loader.systemd-boot.xbootldrMountPoint
        else
          config.boot.loader.efi.efiSysMountPoint;
      helperDir = "${bootMountPoint}/EFI/ojuny/multiboot";
      entryFile = "${bootMountPoint}/loader/entries/ojuny-other-systems.conf";
      refindAssets = pkgs.runCommand "ojuny-refind-assets" { } ''
        mkdir -p $out
        cp ${refindPackage}/share/refind/refind_x64.efi $out/
        cp -r ${refindPackage}/share/refind/icons $out/
        cp -r ${refindPackage}/share/refind/fonts $out/
        cp -r ${refindPackage}/share/refind/images $out/
      '';
      installScript = pkgs.writeShellApplication {
        name = "ojuny-multiboot";
        runtimeInputs = [ pkgs.coreutils ];
        text = builtins.readFile ./multiboot.sh;
      };
      cleanupScript = pkgs.writeShellApplication {
        name = "ojuny-multiboot-cleanup";
        runtimeInputs = [ pkgs.coreutils ];
        text = builtins.readFile ./multiboot-cleanup.sh;
      };
    in
    {
      options.ojuny.multiboot.enable = lib.mkEnableOption "the rEFInd multiboot helper";

      config = lib.mkMerge [
        (lib.mkIf cfg.enable {
          assertions = [
            {
              assertion = pkgs.stdenv.hostPlatform.system == "x86_64-linux";
              message = "The rEFInd multiboot helper is supported on x86_64-linux only.";
            }
          ];
          systemd.services.ojuny-multiboot = {
            description = "Install the rEFInd multiboot helper and Other systems entry";
            wantedBy = [ "multi-user.target" ];
            after = [ "local-fs.target" ];
            before = [ "shutdown.target" ];
            unitConfig = {
              ConditionPathExists = "/sys/firmware/efi";
              ConditionPathIsMountPoint = bootMountPoint;
            };
            environment = {
              OJUNY_BOOT_MOUNT = bootMountPoint;
              OJUNY_HELPER_DIR = helperDir;
              OJUNY_ENTRY_FILE = entryFile;
              OJUNY_REFIND_ASSETS = refindAssets;
            };
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
              ExecStart = "${installScript}/bin/ojuny-multiboot";
            };
          };
        })
        (lib.mkIf (!cfg.enable) {
          systemd.services.ojuny-multiboot-cleanup = {
            description = "Remove the rEFInd multiboot helper";
            wantedBy = [ "multi-user.target" ];
            after = [ "local-fs.target" ];
            before = [ "shutdown.target" ];
            unitConfig = {
              ConditionPathExists = "/sys/firmware/efi";
              ConditionPathIsMountPoint = bootMountPoint;
            };
            environment = {
              OJUNY_HELPER_DIR = helperDir;
              OJUNY_ENTRY_FILE = entryFile;
            };
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
              ExecStart = "${cleanupScript}/bin/ojuny-multiboot-cleanup";
            };
          };
        })
      ];
    };

  flake.modules.nixos.system-bootorder =
    { config, lib, pkgs, ... }:
    let
      bootMountPoint =
        if config.boot.loader.systemd-boot.xbootldrMountPoint != null then
          config.boot.loader.systemd-boot.xbootldrMountPoint
        else
          config.boot.loader.efi.efiSysMountPoint;
      recoveryEnabled = config.ojuny.recovery.enable;
      recoveryFile = "${bootMountPoint}/EFI/ojuny/recovery/ojuny-recovery.efi";
    in
    {
      config = {
        environment.systemPackages = [ pkgs.efibootmgr ];
        systemd.services.ojuny-bootorder = {
          description = "Keep Obunny entries first among internal boot entries";
          wantedBy = [ "multi-user.target" ];
          after =
            [ "local-fs.target" ]
            ++ lib.optional recoveryEnabled "ojuny-recovery.service"
            ++ lib.optional config.ojuny.multiboot.enable "ojuny-multiboot.service";
          before = [ "shutdown.target" ];
          unitConfig.ConditionPathExists = "/sys/firmware/efi";
          environment = {
            OJUNY_BOOT_MOUNT = bootMountPoint;
            OJUNY_RECOVERY_FILE = recoveryFile;
            OJUNY_RECOVERY_ENABLED = lib.boolToString recoveryEnabled;
          };
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = "${self.packages.${pkgs.stdenv.hostPlatform.system}.ojuny-bootorder}/bin/ojuny-bootorder";
          };
        };
      };
    };
}
