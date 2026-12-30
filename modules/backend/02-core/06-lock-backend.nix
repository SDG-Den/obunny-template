{ self, ... }:
{
  flake.modules.nixos.system-lock-backend =
    { ... }:
    {
      config = { };
    };
}
