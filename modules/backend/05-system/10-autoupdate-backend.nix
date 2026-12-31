{ self, ... }:
{
  flake.modules.nixos.system-autoupdate-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.autoupdate;
      primary = config.ojuny.primaryUser;
      primaryHome = "/home/${primary}";
      repoPath =
        if lib.hasPrefix "/" config.ojuny.repoPath then
          config.ojuny.repoPath
        else
          "/home/${primary}/${config.ojuny.repoPath}";
      helper = import ../../../packages/autoupdate.nix {
        inherit pkgs primaryHome repoPath;
        primaryUser = primary;
        remote = cfg.remote;
        branch = cfg.branch;
        plymouth = config.boot.plymouth.package;
      };

      plymouthStatus = pkgs.writeShellApplication {
        name = "obunny-autoupdate-status";
        runtimeInputs = [
          pkgs.coreutils
          config.boot.plymouth.package
        ];
        text = ''
          if [ -e /run/plymouth/pid ]; then
            plymouth update --status="obunny:$1:$2" >/dev/null 2>&1 || true
          fi
        '';
      };
    in
    {
      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = config.users.users ? ${primary};
            message = "ojuny.autoupdate.enable requires the primary user '${primary}'.";
          }
        ];

        programs.git.enable = lib.mkDefault true;
        programs.git.config.safe.directory = repoPath;

        system.autoUpgrade = {
          enable = true;
          operation = "switch";
          flake = "${repoPath}#${config.ojuny.systemHost}";
          upgrade = false;
          allowReboot = false;
          randomizedDelaySec = "0";
          persistent = false;
          runGarbageCollection = false;
        };

        systemd.services.nixos-upgrade = {
          wantedBy = lib.mkForce [ "multi-user.target" ];
          after = [ "local-fs.target" ];
          before = [
            "plymouth-quit.service"
            "plymouth-quit-wait.service"
            "display-manager.service"
          ];
          startAt = lib.mkForce [ ];
          unitConfig = {
            RequiresMountsFor = lib.escapeShellArg repoPath;
            ConditionPathIsDirectory = repoPath;
          };
          serviceConfig = {
            ExecCondition = "${helper}/bin/obunny-autoupdate-fetch";
          }
          // lib.optionalAttrs config.boot.plymouth.enable {
            ExecStartPre = "${plymouthStatus}/bin/obunny-autoupdate-status 35 'Building update'";
            ExecStartPost = "${plymouthStatus}/bin/obunny-autoupdate-status 95 'Finishing update'";
          };
        };
      };
    };
}
