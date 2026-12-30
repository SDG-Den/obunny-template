{ pkgs, self }:
pkgs.testers.nixosTest {
  name = "obunny-features";

  nodes.machine =
    { config, lib, pkgs, ... }:
    {
      imports = [ self.modules.nixos.host-imports ];

      config = {
        system.stateVersion = lib.mkForce "26.11";
        fileSystems."/" = lib.mkForce {
          device = "/dev/vda1";
          fsType = "ext4";
        };
        boot.loader.systemd-boot.enable = lib.mkForce false;
        boot.loader.grub.enable = lib.mkForce false;
        networking.hostName = "obunny-test";
        desktop.obunny.greeter.enable = lib.mkForce false;
        desktop.obunny.waybar.enable = false;
        desktop.obunny.notifications.enable = false;
        services.nix-connect.enable = lib.mkForce false;
        services.nix-web-gui.enable = lib.mkForce false;
        services.nix-settings-gui.enable = lib.mkForce false;
        ojuny.obunny.terminal.enable = true;
        ojuny.obunny.flatpak.enable = true;
        ojuny.obunny.browser.allow = [ ];
        ojuny.obunny.browser.deny = [ ];
        ojuny.obunny.timelock.perApp = [
          {
            appId = "firefox";
            minutes = 30;
          }
        ];
      };
    };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    machine.succeed("test -f /etc/ojuny/flake-path")
    machine.succeed("systemctl cat ojuny-timelock | grep -q obunny-timelock")
    machine.succeed("test -f /etc/chromium/policies/managed/extra.json")
    machine.succeed("test ! -e /etc/firefox/policies/policies.json")
    machine.succeed("test -f /etc/profiles/per-user/parent/share/applications/xfce4-terminal.desktop")
    machine.succeed("test -f /etc/profiles/per-user/parent/share/applications/firefox.desktop")
    machine.succeed("test ! -e /etc/profiles/per-user/child/share/applications/firefox.desktop")
    machine.succeed("test -f /etc/blocky/config.yml")
    machine.succeed("getent group wheel >/dev/null")
    machine.succeed("test -f /run/current-system/sw/share/applications/obunny-terminal.desktop")
    machine.succeed("systemctl cat nixos-upgrade | grep -q obunny-autoupdate-fetch")
    machine.succeed("test -d /var/lib/obunny-timelock")
  '';
}
