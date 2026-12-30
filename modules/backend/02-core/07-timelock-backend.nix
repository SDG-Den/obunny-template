{ self, inputs, ... }:
{
  flake.modules.nixos.system-timelock-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny.timelock;
      system = pkgs.stdenv.hostPlatform.system;
      mango = inputs.obunny-desktop.inputs.mangowm.packages.${system}.mango;
      mmsg = "${mango}/bin/mmsg";
      configFile = pkgs.writeText "obunny-timelock.json" (builtins.toJSON {
        enable = cfg.enable;
        targetUser = config.ojuny.childUser;
        dailyMinutes = cfg.dailyMinutes;
        perApp = cfg.perApp;
        strictness = cfg.strictness;
        warnBeforeMinutes = cfg.warnBeforeMinutes;
        graceMinutes = cfg.graceMinutes;
      });
      timelock = import ../../../packages/timelock.nix {
        inherit pkgs mmsg;
      };
    in
    {
      config = lib.mkIf cfg.enable {
        systemd.services.ojuny-timelock = {
          description = "Obunny screen time tracker and notifier";
          wantedBy = [ "multi-user.target" ];
          after = [ "systemd-logind.service" ];
          environment.OBUNNY_TIMELOCK_CONFIG = "${configFile}";
          serviceConfig = {
            Type = "simple";
            ExecStart = "${timelock}/bin/obunny-timelock";
            Restart = "on-failure";
            RestartSec = "5s";
            StateDirectory = "obunny-timelock";
            StateDirectoryMode = "0700";
            UMask = "0077";
          };
        };
      };
    };
}
