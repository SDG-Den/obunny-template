/*
  @menu
  displayname = "Hardware profile";
  icon = "computer-symbolic";
  order = 80;
  description = "Detected hardware and nixos-hardware profile";
  category = "05-System";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-facter =
    { ... }:
    {
      imports = [ self.modules.nixos.system-facter-backend ];

      config = {
        # @option widget = "facter"; label = "Hardware profile"; description = "Reads the generated facter.json and selects a nixos-hardware profile. Apply with nix run .#regenerate-hardware -- --profile-only.";
        ojuny.hardware.profile = "auto";
      };
    };
}
