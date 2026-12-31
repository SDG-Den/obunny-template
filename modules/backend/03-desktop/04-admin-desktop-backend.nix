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

      mkDesktop = name: desktopName: exec: icon: categories:
        pkgs.makeDesktopItem {
          inherit name desktopName exec icon categories;
          terminal = false;
          type = "Application";
        };

      parentAppPackage = name: package: desktopItem:
        pkgs.symlinkJoin {
          name = "obunny-${name}";
          paths = [
            package
            desktopItem
          ];
        };

      parentTerminalPackage = parentAppPackage "parent-terminal" pkgs.xfce4-terminal (
        mkDesktop "obunny-parent-terminal" "Terminal" "${pkgs.xfce4-terminal}/bin/xfce4-terminal"
          "utilities-terminal"
          [ "System" "TerminalEmulator" ]
      );
      parentBrowserPackage = parentAppPackage "parent-browser" pkgs.firefox (
        mkDesktop "obunny-parent-browser" "Web Browser" "${pkgs.firefox}/bin/firefox %u"
          "firefox"
          [ "Network" "WebBrowser" ]
      );
      parentSettingsPackage = parentAppPackage "parent-settings" config.services.nix-settings-gui.package (
        mkDesktop "obunny-parent-settings" "Settings"
          "${config.services.nix-settings-gui.package}/bin/nix-settings-gui"
          "preferences-system"
          [ "Settings" "System" ]
      );
    in
    {
      imports = [ inputs.nix-settings-gui.nixosModules.default ];

      config = {
        services.nix-settings-gui.enable = cfg.nixSettingsGui;
        services.nix-settings-gui.withOjunyWidgets = false;
        services.nix-settings-gui.integration = {
          rebuildCommand = "sudo ojuny rebuild";
          terminalCommand = "${pkgs.xfce4-terminal}/bin/xfce4-terminal -x ${lib.getExe config.users.users.${primary}.shell} -c '{cmd}'";
          showSplashOnReload = false;
          reloadCommand = "";
        };

        environment.systemPackages = lib.optional config.services.nix-settings-gui.enable
          inputs.ojuny-cli.packages.${pkgs.stdenv.hostPlatform.system}.default;

        users.users.${primary} = {
          packages = [
            pkgs.xfce4-terminal
            pkgs.firefox
          ]
          ++ lib.optional config.services.nix-settings-gui.enable config.services.nix-settings-gui.package;
          extraGroups = lib.optional (cfg.enable && cfg.group != "wheel") cfg.group;
        };

        ojuny.obunny.appEntries = {
          parent-terminal = {
            package = parentTerminalPackage;
            desktop = "obunny-parent-terminal.desktop";
            icon = "utilities-terminal";
            category = "tools";
            users = [ primary ];
          };
          parent-browser = {
            package = parentBrowserPackage;
            desktop = "obunny-parent-browser.desktop";
            icon = "firefox";
            category = "tools";
            users = [ primary ];
          };
        }
        // lib.optionalAttrs config.services.nix-settings-gui.enable {
          parent-settings = {
            package = parentSettingsPackage;
            desktop = "obunny-parent-settings.desktop";
            icon = "preferences-system";
            category = "session";
            users = [ primary ];
          };
        };

        ojuny.obunny.drawer.allow = [
          "parent-terminal"
          "parent-browser"
        ]
        ++ lib.optional config.services.nix-settings-gui.enable "parent-settings";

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
