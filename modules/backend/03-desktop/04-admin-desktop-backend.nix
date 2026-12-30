{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-admin-desktop-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny.adminDesktop;
      primary = config.ojuny.primaryUser;
      child = config.ojuny.childUser;

      groupCheck = ''
        if ! ${pkgs.coreutils}/bin/id -Gn \
            | ${pkgs.coreutils}/bin/tr ' ' '\n' \
            | ${pkgs.gnugrep}/bin/grep -Fxq -- ${lib.escapeShellArg cfg.group}; then
          echo ${lib.escapeShellArg "The Obunny admin session is restricted to the ${cfg.group} group."} >&2
          exit 1
        fi
      '';
    in
    {
      imports = [ inputs.nix-settings-gui.nixosModules.default ];

      config = {
        services.nix-settings-gui.enable = cfg.nixSettingsGui;
        services.nix-settings-gui.withOjunyWidgets = false;
        services.nix-settings-gui.integration = {
          rebuildCommand = "sudo ojuny rebuild";
          terminalCommand = "xfce4-terminal -x ${lib.getExe config.users.users.${primary}.shell} -c '{cmd}'";
          showSplashOnReload = false;
          reloadCommand = "";
        };

        users.users.${primary} = {
          packages = [
            pkgs.xfce4-terminal
            pkgs.firefox
          ]
          ++ lib.optional config.services.nix-settings-gui.enable config.services.nix-settings-gui.package;
          extraGroups = lib.optional (cfg.enable && cfg.group != "wheel") cfg.group;
        };

        users.groups = lib.optionalAttrs (cfg.enable && cfg.group != "wheel") {
          ${cfg.group} = { };
        };

        services.xserver.enable = lib.mkIf cfg.enable true;
        services.xserver.desktopManager.xfce.enable = lib.mkIf cfg.enable true;

        services.xserver.desktopManager.session = lib.mkIf cfg.enable (lib.mkForce [
          {
            name = "xfce-admin";
            prettyName = "XFCE Admin";
            desktopNames = [ "XFCE" ];
            bgSupport = true;
            start = ''
              ${groupCheck}
              ${pkgs.runtimeShell} ${pkgs.xfce4-session.xinitrc} &
              waitPID=$!
            '';
          }
        ]);

        services.xserver.displayManager.sessionCommands = lib.mkIf cfg.enable groupCheck;

        assertions = lib.optionals cfg.enable [
          {
            assertion = cfg.group != "" && builtins.match "[a-z_][a-z0-9_-]*" cfg.group != null;
            message = "ojuny.obunny.adminDesktop.group must be a valid Unix group name.";
          }
          {
            assertion = config.users.users ? ${primary};
            message = "The primary parent account '${primary}' is missing.";
          }
          {
            assertion =
              config.users.users ? ${child}
              && !(builtins.elem cfg.group (config.users.users.${child}.extraGroups or [ ]));
            message = "The child account '${child}' must not be in the admin desktop group '${cfg.group}'.";
          }
        ];
      };
    };
}
