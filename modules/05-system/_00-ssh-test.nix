{ self, ... }:
{
  flake.modules.nixos.system-ssh-test =
    { ... }:
    {
      services.openssh.enable = true;
    };
}
