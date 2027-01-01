{ self, ... }:
{
  flake.modules.nixos.applications-terminal-sandbox-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny.terminal;
      child = config.ojuny.childUser;
      group = config.users.users.${child}.group;
      imageFor = {
        debian = "docker.io/library/debian:12";
        ubuntu = "docker.io/library/ubuntu:24.04";
        fedora = "registry.fedoraproject.org/fedora-toolbox:41";
        arch = "docker.io/library/archlinux:latest";
      };
      image = imageFor.${cfg.distribution};
      homeDir = "/home/${child}/.local/share/obunny-terminal/${cfg.distribution}";
      desktopItem = pkgs.makeDesktopItem {
        name = "obunny-terminal";
        desktopName = "Obunny Terminal";
        exec = "${pkgs.foot}/bin/foot ${pkgs.podman}/bin/podman exec -it --workdir /home/kid obunny-terminal /bin/bash -l";
        icon = "utilities-terminal";
        categories = [ "System" "TerminalEmulator" ];
        terminal = false;
        type = "Application";
      };
    in
    {
      config = lib.mkIf cfg.enable {
        virtualisation.podman.enable = true;
        virtualisation.oci-containers.backend = "podman";
        users.users.${child}.linger = true;

        systemd.tmpfiles.rules = [
          "d /home/${child}/.local 0755 ${child} ${group} -"
          "d /home/${child}/.local/share 0755 ${child} ${group} -"
          "d /home/${child}/.local/share/obunny-terminal 0755 ${child} ${group} -"
          "d ${homeDir} 0700 ${child} ${group} -"
        ];

        systemd.services."podman-obunny-terminal".after = [
          "systemd-tmpfiles-setup.service"
          "systemd-tmpfiles-resetup.service"
        ];

        virtualisation.oci-containers.containers.obunny-terminal = {
          image = image;
          entrypoint = "/bin/sleep";
          cmd = [ "infinity" ];
          autoStart = true;
          autoRemoveOnStop = true;
          podman.user = child;
          volumes = [ "${homeDir}:/home/kid" ];
          tmpFs = {
            "/tmp" = [ "rw" "nosuid" "nodev" ];
            "/run" = [ "rw" "nosuid" "nodev" ];
          };
          environment = {
            HOME = "/home/kid";
            TERM = "xterm-256color";
          };
          capabilities = { ALL = false; };
          extraOptions = [
            "--security-opt=no-new-privileges"
            "--pids-limit=512"
          ];
        };

        environment.systemPackages = [ pkgs.foot ];

        ojuny.obunny.appEntries.terminal = {
          package = desktopItem;
          desktop = "obunny-terminal.desktop";
          icon = "utilities-terminal";
          category = "tools";
        };

        ojuny.obunny.drawer.allow = [ "terminal" ];
      };
    };
}
