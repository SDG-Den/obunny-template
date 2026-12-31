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

        # @option widget = "text"; label = "Repository URL"; group = "nix-connect"; advanced = true; description = "Git URL of your fork for nix-connect registration and remote settings. Leave empty to register the installed flake path.";
        ojuny.management.repositoryUrl = "";

        # @option widget = "switch"; label = "Device management GUI"; group = "nix-connect"; advanced = true; visibleWhen.path = "services.nix-connect.enable"; visibleWhen.equals = true; description = "Install the nix-connect GUI for the parent account. Enabled by default.";
        services.nix-connect.gui.enable = true;

        # @option widget = "spin"; label = "Information port"; group = "nix-connect"; advanced = true; min = 1; max = 65535; visibleWhen.path = "services.nix-connect.enable"; visibleWhen.equals = true;
        services.nix-connect.infoPort = 5060;

        # @option widget = "spin"; label = "Control port"; group = "nix-connect"; advanced = true; min = 1; max = 65535; visibleWhen.path = "services.nix-connect.enable"; visibleWhen.equals = true;
        services.nix-connect.controlPort = 5061;

        # @option widget = "switch"; label = "Open firewall"; group = "nix-connect"; visibleWhen.path = "services.nix-connect.enable"; visibleWhen.equals = true;
        services.nix-connect.openFirewall = true;

        # @option widget = "switch"; label = "Detect LAN automatically"; group = "nix-connect"; visibleWhen.path = "services.nix-connect.enable"; visibleWhen.equals = true;
        services.nix-connect.discovery.auto = true;

        # @option widget = "switch"; label = "Remote sessions"; group = "nix-connect"; advanced = true; visibleWhen.path = "services.nix-connect.enable"; visibleWhen.equals = true; description = "Allow other systems to remote into or cast to this device. Outbound remote-in and cast are always available.";
        services.nix-connect.remote.enable = false;

        # @option widget = "switch"; label = "Remote clipboard"; group = "nix-connect"; advanced = true; visibleWhen.path = "services.nix-connect.remote.enable"; visibleWhen.equals = true; description = "Sync UTF-8 text between this device and the other end of a remote-in session.";
        services.nix-connect.remote.clipboard = true;

        # @option widget = "switch"; label = "Auto-accept casts"; group = "nix-connect"; advanced = true; visibleWhen.path = "services.nix-connect.remote.enable"; visibleWhen.equals = true; description = "Start incoming Moonlight casts without a local approval prompt.";
        services.nix-connect.remote.autoAcceptCast = false;

        # @option widget = "spin"; label = "Remote idle timeout"; group = "nix-connect"; advanced = true; min = 10; max = 3600; unit = "s"; visibleWhen.path = "services.nix-connect.remote.enable"; visibleWhen.equals = true; description = "Seconds without a connected client before a Sunshine session stops.";
        services.nix-connect.remote.idleTimeout = 120;

        # @option widget = "dropdown"; label = "Remote capture"; group = "nix-connect"; advanced = true; choices = [ "kms" "auto" "wlr" "portal" ]; visibleWhen.path = "services.nix-connect.remote.enable"; visibleWhen.equals = true; description = "Sunshine capture backend. KMS captures any active display or TTY.";
        services.nix-connect.remote.capture = "kms";

        # @option widget = "text"; label = "Remote display output"; group = "nix-connect"; advanced = true; visibleWhen.path = "services.nix-connect.remote.enable"; visibleWhen.equals = true; description = "Optional Sunshine output name. Empty selects the only connected output automatically and opens wlr-chooser when multiple outputs are connected.";
        services.nix-connect.remote.output = "";

        # @option widget = "switch"; label = "Web settings GUI"; group = "nix-web-gui"; description = "Serve nix-web-gui for the parent. Disabled by default.";
        services.nix-web-gui.enable = false;

        # @option widget = "spin"; label = "Port"; group = "nix-web-gui"; min = 1; max = 65535; visibleWhen.path = "services.nix-web-gui.enable"; visibleWhen.equals = true;
        services.nix-web-gui.port = 8787;

        # @option widget = "switch"; label = "Allow access from other devices"; group = "nix-web-gui"; visibleWhen.path = "services.nix-web-gui.enable"; visibleWhen.equals = true; description = "Bind all interfaces and open the firewall port.";
        services.nix-web-gui.allowRemote = false;

        # @option widget = "list"; label = "Allowed groups"; group = "nix-web-gui"; visibleWhen.path = "services.nix-web-gui.allowRemote"; visibleWhen.equals = true;
        services.nix-web-gui.allowedGroups = [ "wheel" ];
      };
    };
}
