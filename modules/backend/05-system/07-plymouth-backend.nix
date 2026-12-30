{ self, ... }:
{
  flake.modules.nixos.system-plymouth-backend =
    { config, lib, ... }:
    {
      options.ojuny.plymouth.enable = lib.mkEnableOption "the Plymouth boot splash";

      config = lib.mkIf config.ojuny.plymouth.enable {
        boot.plymouth = {
          enable = true;
          theme = lib.mkForce "bgrt";
        };
      };
    };
}
