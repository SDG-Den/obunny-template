/*
  @menu
  displayname = "Browser";
  icon = "web-browser-symbolic";
  order = 70;
  description = "Child-safe browser selection, shared policy and DNS filter";
  category = "04-Apps";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.applications-browser =
    { ... }:
    {
      imports = [ self.modules.nixos.applications-browser-backend ];

      config = {
        # @option widget = "switch"; label = "Browser"; group = "Browser"; description = "Install the child-safe browser tools and shared web policy.";
        ojuny.obunny.browser.enable = true;

        # @option widget = "dropdown"; label = "Default browser"; group = "Browser"; choices = [ "firefox" "chromium" ]; description = "Chromium is the default and serves the child browser role and all web apps. Firefox means hardened Firefox ESR.";
        ojuny.obunny.browser.default = "chromium";

        # @option widget = "switch"; label = "DNS ad and family filter"; group = "DNS filter"; description = "Run local Blocky DNS filtering on loopback and use it as the system resolver.";
        ojuny.obunny.browser.dnsFilter = true;

        # @option widget = "list"; itemType = "string"; label = "Allowed URLs"; group = "Policy"; itemLabel = "pattern"; addLabel = "Add allow pattern"; description = "URLs, IPs and wildcard patterns for the shared browser and web app policy. A non-empty explicit allow list activates default-deny mode for all other URLs. Enabled webapps are added automatically without activating default-deny.";
        ojuny.obunny.browser.allow = [ ];

        # @option widget = "list"; itemType = "string"; label = "Blocked URLs"; group = "Policy"; itemLabel = "pattern"; addLabel = "Add deny pattern"; description = "URLs, IPs and wildcard patterns blocked by the shared policy. Overlap with allow entries or enabled webapp URLs fails evaluation.";
        ojuny.obunny.browser.deny = [ "https://www.pornhub.com" ];
      };
    };
}
