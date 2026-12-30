/*
  @menu
  displayname = "Networking";
  icon = "network-wireless-symbolic";
  order = 20;
  description = "NetworkManager and firewall";
  category = "05-System";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-networking =
    { ... }:
    {
      imports = [ self.modules.nixos.system-networking-backend ];

      config = {
        # @option widget = "switch"; label = "NetworkManager"; group = "Network";
        networking.networkmanager.enable = true;

        # @option widget = "list"; label = "DNS servers"; group = "DNS"; description = "Static resolvers; leave empty to use DHCP.";
        networking.nameservers = [ ];

        # @option widget = "text"; label = "Domain"; group = "DNS";
        networking.domain = "";

        # @option widget = "switch"; label = "Firewall"; group = "Firewall";
        networking.firewall.enable = true;

        # @option widget = "list"; label = "Open TCP ports"; group = "Firewall"; visibleWhen.path = "networking.firewall.enable"; visibleWhen.equals = true;
        networking.firewall.allowedTCPPorts = [ ];

        # @option widget = "list"; label = "Open UDP ports"; group = "Firewall"; visibleWhen.path = "networking.firewall.enable"; visibleWhen.equals = true;
        networking.firewall.allowedUDPPorts = [ ];

        # @option widget = "list"; label = "Trusted interfaces"; group = "Firewall"; visibleWhen.path = "networking.firewall.enable"; visibleWhen.equals = true;
        networking.firewall.trustedInterfaces = [ ];
      };
    };
}
