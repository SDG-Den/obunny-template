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
        ojuny.obunny.adminDesktop.enable = true;
        ojuny.obunny.terminal.enable = true;
        ojuny.obunny.flatpak.enable = true;
        ojuny.obunny.browser.allow = [
          "https://example.com"
          "*://*.allowed.test"
          "192.168.1.10"
        ];
        ojuny.obunny.browser.deny = [
          "*://*.blocked.test"
          "10.0.0.1"
        ];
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
    machine.succeed("grep -q URLAllowlist /etc/chromium/policies/managed/obunny.json")
    machine.succeed("grep -q URLBlocklist /etc/chromium/policies/managed/obunny.json")
    machine.succeed("getent group wheel >/dev/null")
    machine.succeed("systemctl cat obunny-flatpak-install | grep -q obunny-flatpak-install")
    machine.succeed("test -f /run/current-system/sw/share/applications/obunny-terminal.desktop")
    machine.succeed("systemctl cat nixos-upgrade | grep -q obunny-autoupdate-fetch")
    machine.succeed("systemctl cat obunny-screensaver | grep -q obunny-screensaver-idle")
  '';
}
