{ self, ... }:
{
  flake.modules.nixos.system-power-backend =
    { config, lib, ... }:
    let
      lid =
        if config.ojuny.power.lidPolicy == "ignore" then
          "ignore"
        else if config.ojuny.power.lidPolicy == "clamshell" then
          "suspend"
        else
          "suspend";
      lidDocked =
        if config.ojuny.power.lidPolicy == "clamshell" then
          "ignore"
        else
          lid;
    in
    {
      config = {
        services.upower.enable = lib.mkDefault true;
        services.logind.settings.Login = {
          HandleLidSwitch = lid;
          HandleLidSwitchExternalPower = lid;
          HandleLidSwitchDocked = lidDocked;
        };
      };
    };
}
