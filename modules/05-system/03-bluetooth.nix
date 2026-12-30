/*
  @menu
  displayname = "Bluetooth";
  icon = "bluetooth-active-symbolic";
  order = 30;
  description = "Bluetooth pairing and services";
  category = "05-System";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-bluetooth =
    { ... }:
    {
      config = {
        # @option widget = "switch"; label = "Bluetooth"; group = "Bluetooth";
        hardware.bluetooth.enable = true;

        # @option widget = "switch"; label = "Power on at boot"; group = "Bluetooth"; visibleWhen.path = "hardware.bluetooth.enable"; visibleWhen.equals = true;
        hardware.bluetooth.powerOnBoot = false;

        # @option widget = "switch"; label = "Blueman applet"; group = "Bluetooth"; visibleWhen.path = "hardware.bluetooth.enable"; visibleWhen.equals = true;
        services.blueman.enable = true;
      };
    };
}
