/*
  @menu
  displayname = "Web apps";
  icon = "web-browser-symbolic";
  order = 60;
  description = "Chromium web apps governed by the shared browser policy";
  category = "04-Apps";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.applications-webapps =
    { ... }:
    {
      imports = [ self.modules.nixos.applications-webapps-backend ];

      config = {
        # @option widget = "switch"; label = "Enable web apps"; group = "Web apps"; description = "Generate Chromium web app launchers and desktop entries governed by the shared browser policy.";
        ojuny.obunny.webappsEnable = true;

        # @option widget = "table-attrset"; label = "Web apps"; group = "Web apps"; columns = [ "enable" "name" "url" "icon" ]; columnTypes = [ "bool" "str" "str" "icon" ]; iconDir = "./icons";
        ojuny.obunny.webapps = {
          # @table-item label = "YouTube";
          youtube = {
            enable = true;
            name = "YouTube";
            url = "https://www.youtube.com";
            icon = null;
          };
          row = {
            enable = true;
            name = "jellyfin";
            url = "http://jellyfin.homeserver.lan";
            icon = null;
          };
        };
      };
    };

  flake.modules.homeManager.applications-webapps =
    {
      config,
      osConfig,
      lib,
      ...
    }:
    let
      cfg = osConfig.ojuny.obunny;
      enabled = lib.filterAttrs (_: app: app.enable) cfg.webapps;
    in
    {
      imports = [ inputs.chromium-webapps.homeManagerModules.default ];

      config = {
        programs.chromium-webapps.enable = cfg.browser.enable && cfg.webappsEnable && enabled != { };
        programs.chromium-webapps.webApps = lib.mapAttrsToList (
          _: app:
          {
            inherit (app) name url;
          }
          // lib.optionalAttrs (app.icon != null) {
            inherit (app) icon;
          }
        ) enabled;
      };
    };
}
