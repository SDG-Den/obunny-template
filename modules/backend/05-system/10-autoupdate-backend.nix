{ self, ... }:
{
  flake.modules.nixos.system-autoupdate-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.autoupdate;
      updater = import ../../../packages/autoupdate.nix {
        inherit pkgs;
        repoPath = config.environment.variables.OJUNY_REPO_PATH;
        remote = cfg.remote;
        branch = cfg.branch;
        host = config.networking.hostName;
      };
    in
    {
      config = lib.mkIf cfg.enable {
        systemd.services.obunny-autoupdate = {
          description = "Pull and apply the latest remote Obunny configuration";
          wantedBy = [ "multi-user.target" ];
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          before = [ "display-manager.service" ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = "${updater}/bin/obunny-autoupdate";
            TimeoutStartSec = "15min";
          };
        };
      };
    };
}
