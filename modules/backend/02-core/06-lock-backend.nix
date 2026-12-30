{ self, ... }:
{
  flake.modules.nixos.system-lock-backend =
    { config, lib, ... }:
    {
      config = lib.mkIf config.desktop.obunny.lock.enable {
        programs.gtklock.enable = true;

        security.pam.services.gtklock.allowNullPassword = true;
      };
    };
}
