{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-admin-desktop-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny.adminDesktop;
      sessionWrapper = pkgs.writeShellScriptBin "obunny-xfce-admin" ''
        set -eu
        if ! id -Gn | tr ' ' '\n' | grep -qx ${pkgs.lib.escapeShellArg cfg.group}; then
          echo "The Obunny admin session is restricted to the ${cfg.group} group." >&2
          exit 1
        fi
        exec ${pkgs.xfce.xfce4-session}/bin/startxfce4
      '';
      sessionPackage = pkgs.runCommand "obunny-xfce-admin-session" { } ''
        mkdir -p $out/share/xsessions
        cat >$out/share/xsessions/obunny-xfce-admin.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=XFCE Admin
Comment=Parent XFCE session
Exec=${sessionWrapper}/bin/obunny-xfce-admin
DesktopNames=XFCE
EOF
      '';
    in
    {
      config = {
        services.nix-settings-gui.enable = cfg.nixSettingsGui;

        users.groups = lib.optionalAttrs cfg.enable {
          ${cfg.group} = { };
        };

        users.users.${config.ojuny.primaryUser}.extraGroups = lib.optional cfg.enable cfg.group;

        services.xserver.enable = lib.mkIf cfg.enable true;
        services.xserver.desktopManager.xfce.enable = lib.mkIf cfg.enable true;
        services.displayManager.sessionPackages = lib.mkIf cfg.enable [ sessionPackage ];
      };
    };
}
