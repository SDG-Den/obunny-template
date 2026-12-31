{ self, ... }:
{
  flake.modules.nixos.applications-webapps-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny;
      child = config.ojuny.childUser;
      childHome = "/home/${child}";
      enabled = lib.filterAttrs (_: app: app.enable) cfg.webapps;

      entries = lib.mapAttrs' (
        id: app:
        let
          icon = if app.icon != null then "chromium-webapp-${app.name}" else "web-browser";
          desktopItem = pkgs.makeDesktopItem {
            name = app.name;
            desktopName = app.name;
            exec = "${pkgs.chromium}/bin/chromium --app=${app.url} \"--user-data-dir=${childHome}/.config/chromium-webapps/${app.name}\" --no-default-browser-check --disable-features=GlobalShortcutsPortal";
            icon = icon;
            categories = [ "Network" "WebBrowser" ];
            terminal = false;
            type = "Application";
          };
        in
        lib.nameValuePair "webapp-${id}" {
          package = desktopItem;
          desktop = "${app.name}.desktop";
          inherit icon;
          category = "tools";
        }
      ) enabled;
    in
    {
      config = lib.mkIf (cfg.browser.enable && cfg.webappsEnable) {
        ojuny.obunny.appEntries = entries;
        ojuny.obunny.drawer.allow = map (id: "webapp-${id}") (lib.attrNames enabled);
      };
    };
}
