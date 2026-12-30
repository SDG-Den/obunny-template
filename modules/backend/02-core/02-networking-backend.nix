{ self, ... }:
{
  flake.modules.nixos.system-networking-backend =
    { config, lib, ... }:
    {
      config = {
        networking.firewall.enable = lib.mkDefault true;
        services.resolved.enable = lib.mkDefault false;
      };
    };
}
