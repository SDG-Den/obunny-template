{ self, inputs, ... }:
{
  flake.modules.nixos.host-imports = {
    imports = [
      inputs.obunny-desktop.nixosModules.default

      self.modules.nixos.obunny-options
      self.modules.nixos.obunny-apps
      self.modules.nixos.system-hardware-profile
      self.modules.nixos.system-hardware-quirks
      self.modules.nixos.users-user-editor
      self.modules.nixos.users-backend

      self.modules.nixos.system-configuration
      self.modules.nixos.system-hardware
      self.modules.nixos.system-bootloader
      self.modules.nixos.system-facter
      self.modules.nixos.system-secureboot
      self.modules.nixos.system-recovery-backend
      self.modules.nixos.system-multiboot-backend
      self.modules.nixos.system-bootorder
      self.modules.nixos.system-networking
      self.modules.nixos.system-bluetooth
      self.modules.nixos.system-graphics
      self.modules.nixos.system-plymouth
      self.modules.nixos.system-power
      self.modules.nixos.system-lock
      self.modules.nixos.system-management
      self.modules.nixos.system-timelock
      self.modules.nixos.system-autoupdate

      self.modules.nixos.users
      self.modules.nixos.users-commonsettings

      self.modules.nixos.desktop-display
      self.modules.nixos.desktop-input
      self.modules.nixos.desktop-git
      self.modules.nixos.desktop-nix
      self.modules.nixos.desktop-audio
      self.modules.nixos.desktop-style-theme
      self.modules.nixos.desktop-screensaver
      self.modules.nixos.desktop-appdrawer
      self.modules.nixos.desktop-admin-desktop

      self.modules.nixos.applications-applist
      self.modules.nixos.applications-terminal-sandbox
      self.modules.nixos.applications-office
      self.modules.nixos.applications-flatpak
      self.modules.nixos.applications-educational
      self.modules.nixos.applications-webapps
      self.modules.nixos.applications-browser
    ];

    config = {
      desktop.obunny.enable = true;

      home-manager.sharedModules = [
        self.modules.homeManager.users-user-editor
        self.modules.homeManager.applications-webapps
      ];
    };
  };
}
