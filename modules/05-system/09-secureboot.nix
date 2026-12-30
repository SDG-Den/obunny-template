/*
  @menu
  displayname = "Secure Boot";
  icon = "security-high-symbolic";
  order = 90;
  description = "Optional UEFI Secure Boot and boot entries";
  category = "05-System";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-secureboot =
    { config, lib, pkgs, ... }:
    {
      imports = [
        inputs.lanzaboote.nixosModules.lanzaboote
        self.modules.nixos.system-secureboot-backend
      ];

      # @option widget = "secureboot"; label = "Secure Boot";
      boot.lanzaboote.enable = false;

      boot.lanzaboote.pkiBundle = "/var/lib/sbctl";

      environment.systemPackages = [ pkgs.sbctl ];

      boot.loader.systemd-boot.enable =
        lib.mkIf config.boot.lanzaboote.enable (lib.mkForce false);
      boot.loader.grub.enable =
        lib.mkIf config.boot.lanzaboote.enable (lib.mkForce false);

      # @option widget = "switch"; label = "Other systems"; group = "Boot entries";
      ojuny.multiboot.enable = false;

      # @option widget = "switch"; label = "Enable recovery UKI"; group = "Boot entries";
      ojuny.recovery.enable = true;
    };
}
