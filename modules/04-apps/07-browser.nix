/*
  @menu
  displayname = "Browser";
  icon = "web-browser-symbolic";
  order = 70;
  description = "Browser selection and shared allow and deny policy";
  category = "04-Apps";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.applications-browser =
    { ... }:
    {
      imports = [ self.modules.nixos.applications-browser-backend ];

      config = {
        # @option widget = "switch"; label = "Browser"; group = "Browser";
        ojuny.obunny.browser.enable = true;

        # @option widget = "dropdown"; label = "Default browser"; group = "Browser"; choices = [ "firefox" "chromium" ];
        ojuny.obunny.browser.default = "firefox";

        # @option widget = "list"; label = "Allowed URLs"; group = "Policy"; itemLabel = "pattern"; addLabel = "Add allow pattern"; description = "URLs, IPs and wildcard patterns allowed by both the browser and web apps.";
        ojuny.obunny.browser.allow = [ ];

        # @option widget = "list"; label = "Blocked URLs"; group = "Policy"; itemLabel = "pattern"; addLabel = "Add deny pattern"; description = "URLs, IPs and wildcard patterns blocked by both the browser and web apps.";
        ojuny.obunny.browser.deny = [ ];
      };
    };
}
