/*
  @menu
  displayname = "Terminal sandbox";
  icon = "utilities-terminal-symbolic";
  order = 20;
  description = "Sandboxed terminal inside distrobox";
  category = "04-Apps";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.applications-terminal-sandbox =
    { ... }:
    {
      imports = [ self.modules.nixos.applications-terminal-sandbox-backend ];

      config = {
        # @option widget = "switch"; label = "Terminal"; group = "Terminal sandbox"; description = "Provide a distrobox terminal instead of a host terminal.";
        ojuny.obunny.terminal.enable = false;

        # @option widget = "dropdown"; label = "Distribution"; group = "Terminal sandbox"; choices = [ "debian" "ubuntu" "fedora" "arch" ]; visibleWhen.path = "ojuny.obunny.terminal.enable"; visibleWhen.equals = true;
        ojuny.obunny.terminal.distribution = "debian";
      };
    };
}
