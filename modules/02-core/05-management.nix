/*
  @menu
  displayname = "Management";
  icon = "network-server-symbolic";
  order = 50;
  description = "nix-connect and optional nix-web-gui";
  category = "02-Core";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-management =
    { ... }:
    {
      imports = [ self.modules.nixos.system-management-backend ];

      config = {
        # @option widget = "switch"; label = "Device management"; group = "nix-connect"; description = "Discover and manage devices on the LAN.";
        services.nix-connect.enable = true;

        # @option widget = "switch"; label = "Device management GUI"; group = "nix-connect"; visibleWhen.path = "services.nix-connect.enable"; visibleWhen.equals = true;
        services.nix-connect.gui.enable = false;

        # @option widget = "spin"; label = "Information port"; group = "nix-connect"; min = 1; max = 65535; visibleWhen.path = "services.nix-connect.enable"; visibleWhen.equals = true;
        services.nix-connect.infoPort = 5060;

        # @option widget = "spin"; label = "Control port"; group = "nix-connect"; min = 1; max = 65535; visibleWhen.path = "services.nix-connect.enable"; visibleWhen.equals = true;
        services.nix-connect.controlPort = 5061;

        # @option widget = "switch"; label = "Open firewall"; group = "nix-connect"; visibleWhen.path = "services.nix-connect.enable"; visibleWhen.equals = true;
        services.nix-connect.openFirewall = true;

        # @option widget = "switch"; label = "Detect LAN automatically"; group = "nix-connect"; visibleWhen.path = "services.nix-connect.enable"; visibleWhen.equals = true;
        services.nix-connect.discovery.auto = true;

        # @option widget = "switch"; label = "Web settings GUI"; group = "nix-web-gui"; description = "Serve nix-web-gui for the parent. Disabled by default.";
        services.nix-web-gui.enable = false;

        # @option widget = "text"; label = "Listen address"; group = "nix-web-gui"; visibleWhen.path = "services.nix-web-gui.enable"; visibleWhen.equals = true;
        services.nix-web-gui.listenAddress = "127.0.0.1";

        # @option widget = "spin"; label = "Port"; group = "nix-web-gui"; min = 1; max = 65535; visibleWhen.path = "services.nix-web-gui.enable"; visibleWhen.equals = true;
        services.nix-web-gui.port = 8787;

        # @option widget = "switch"; label = "Open firewall"; group = "nix-web-gui"; visibleWhen.path = "services.nix-web-gui.enable"; visibleWhen.equals = true;
        services.nix-web-gui.openFirewall = false;

        # @option widget = "switch"; label = "Allow remote access"; group = "nix-web-gui"; visibleWhen.path = "services.nix-web-gui.enable"; visibleWhen.equals = true;
        services.nix-web-gui.allowRemote = false;

        # @option widget = "list"; label = "Allowed groups"; group = "nix-web-gui"; visibleWhen.path = "services.nix-web-gui.enable"; visibleWhen.equals = true;
        services.nix-web-gui.allowedGroups = [ "wheel" ];
      };
    };
}
