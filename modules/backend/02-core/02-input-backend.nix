{ self, ... }:
{
  flake.modules.nixos.desktop-input-backend =
    { config, lib, ... }:
    {
      config = {
        environment.sessionVariables = {
          XKB_DEFAULT_LAYOUT = config.services.xserver.xkb.layout;
        }
        // lib.optionalAttrs (config.services.xserver.xkb.variant != "") {
          XKB_DEFAULT_VARIANT = config.services.xserver.xkb.variant;
        };
      };
    };
}
