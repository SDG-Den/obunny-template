{ self, ... }:
{
  flake.modules.nixos.applications-flatpak-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny.flatpak;
      installRefs = pkgs.writeShellApplication {
        name = "obunny-flatpak-install";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.flatpak
          pkgs.gnugrep
        ];
        text = ''
          set -eu
          flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo || true
          ${pkgs.lib.concatMapStringsSep "\n" (ref: "flatpak install --system -y flathub ${pkgs.lib.escapeShellArg ref} || true") cfg.apps}
        '';
      };
    in
    {
      config = lib.mkIf cfg.enable {
        environment.systemPackages = [ pkgs.flatpak ];

        systemd.services.obunny-flatpak-install = {
          description = "Install declarative Obunny Flatpak references";
          wantedBy = [ "multi-user.target" ];
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = "${installRefs}/bin/obunny-flatpak-install";
          };
        };
      };
    };
}
