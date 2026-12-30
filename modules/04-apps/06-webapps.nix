/*
  @menu
  displayname = "Web apps";
  icon = "web-browser-symbolic";
  order = 60;
  description = "Web apps governed by the shared browser policy";
  category = "04-Apps";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.applications-webapps =
    { ... }:
    {
      imports = [ self.modules.nixos.applications-webapps-backend ];

      config = {
        # @option widget = "table-attrset"; label = "Web apps"; group = "Web apps"; columns = [ "enable" "name" "url" ]; columnTypes = [ "bool" "str" "str" ]; keyEditable = true;
        ojuny.obunny.webapps = {
          /* @table-item label = "YouTube"; */
          youtube = {
            enable = true;
            name = "YouTube";
            url = "https://www.youtube.com";
          };
        };
      };
    };
}
