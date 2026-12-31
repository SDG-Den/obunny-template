{ self, inputs, ... }:
{
  flake.modules.nixos.system-hardware-quirks =
    { ... }:
    {
    imports = [ ];
    };
}
