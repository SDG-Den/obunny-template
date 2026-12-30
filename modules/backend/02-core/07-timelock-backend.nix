{ self, inputs, ... }:
{
  flake.modules.nixos.system-timelock-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny.timelock;
      configFile = pkgs.writeText "obunny-timelock.json" (builtins.toJSON {
        enable = cfg.enable;
        dailyMinutes = cfg.dailyMinutes;
        perApp = cfg.perApp;
        strictness = cfg.strictness;
        warnBeforeMinutes = cfg.warnBeforeMinutes;
        graceMinutes = cfg.graceMinutes;
      });
      timelock = import ../../../packages/timelock.nix {
        inherit pkgs;
        inherit configFile;
      };
    in
    {
      config = lib.mkIf cfg.enable {
        systemd.services.ojuny-timelock = {
          description = "Obunny screen time tracker and notifier";
          wantedBy = [ "graphical.target" ];
          after = [ "graphical.target" ];
          serviceConfig = {
            User = config.ojuny.primaryUser;
            ExecStart = "${timelock}/bin/obunny-timelock";
            Restart = "on-failure";
            RestartSec = "5s";
          };
        };
      };
    };
}
