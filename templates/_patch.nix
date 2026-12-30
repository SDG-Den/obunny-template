{ self, ... }:
{
  flake.modules.nixos.patch-replace =
    { ... }:
    {
      options.ojuny.patch.replace.enable = false;
    };
}
