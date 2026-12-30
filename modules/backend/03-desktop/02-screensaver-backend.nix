{ self, ... }:
{
  flake.modules.nixos.desktop-screensaver-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny.screensaver;
      idle = pkgs.writeShellApplication {
        name = "obunny-screensaver-idle";
        runtimeInputs = [ pkgs.swayidle ];
        text = ''
          exec swayidle -w timeout ${toString (cfg.idleMinutes * 60)} 'obunny-lock'
        '';
      };
    in
    {
      config = lib.mkIf cfg.enable {
        systemd.user.services.obunny-screensaver = {
          description = "Obunny idle lock helper";
          wantedBy = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          serviceConfig = {
            ExecStart = "${idle}/bin/obunny-screensaver-idle";
            Restart = "on-failure";
          };
        };
      };
    };
}
