{ self, ... }:
{
  flake.modules.nixos.users-backend =
    { config, lib, ... }:
    let
      primary = config.ojuny.primaryUser;
      child = config.ojuny.childUser;
      hasAccount = name: config.users.users ? ${name};
      groupsOf = name: config.users.users.${name}.extraGroups or [ ];
    in
    {
      config = {
        services.displayManager.autoLogin = lib.mkIf config.ojuny.childAutoLogin {
          enable = true;
          user = child;
        };

        security.pam.services.login.allowNullPassword = true;

        assertions = [
          {
            assertion = primary != child;
            message = "ojuny.primaryUser and ojuny.childUser must be different accounts.";
          }
          {
            assertion = hasAccount primary;
            message = "The primary parent account '${primary}' is missing.";
          }
          {
            assertion = hasAccount child;
            message = "The child account '${child}' is missing.";
          }
          {
            assertion = builtins.elem "wheel" (groupsOf primary);
            message = "The primary parent account '${primary}' must be in the wheel group.";
          }
          {
            assertion = !(builtins.elem "wheel" (groupsOf child));
            message = "The child account '${child}' must not be in the wheel group.";
          }
          {
            assertion = !(builtins.any (group: builtins.elem group (groupsOf child)) [
              "uinput"
              "docker"
              "libvirtd"
            ]);
            message = "The child account '${child}' must not be in a root-equivalent group.";
          }
        ];
      };
    };
}
