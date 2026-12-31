/*
  @menu
  displayname = "Nix";
  icon = "package-x-generic-symbolic";
  order = 40;
  description = "Nix daemon, store and LAN cache";
  category = "02-Core";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-nix =
    { ... }:
    {
      imports = [ self.modules.nixos.desktop-nix-backend ];

      config = {
        # @option widget = "switch"; label = "Allow unfree packages"; group = "Packages";
        nixpkgs.config.allowUnfree = true;

        # @option widget = "switch"; label = "Automatic garbage collection"; group = "Garbage collection";
        nix.gc.automatic = true;

        # @option widget = "switch"; label = "LAN cache"; group = "LAN cache"; description = "Use LAN caches and share built store paths with other devices on the LAN.";
        services.nix-cache-discovery.enable = true;

        # @option widget = "switch"; label = "Download only"; group = "LAN cache"; description = "Use other LAN caches without serving this machine's store to peers. Enabled by default."; visibleWhen.path = "services.nix-cache-discovery.enable"; visibleWhen.equals = true;
        services.nix-cache-discovery.receive-only = true;

        # @option widget = "spin"; label = "Port"; group = "LAN cache"; min = 1; max = 65535; visibleWhen.path = "services.nix-cache-discovery.enable"; visibleWhen.equals = true; description = "Must match on every device that should share the cache.";
        services.nix-cache-discovery.port = 5055;

        # @option widget = "switch"; label = "Detect LAN automatically"; group = "LAN cache"; visibleWhen.path = "services.nix-cache-discovery.enable"; visibleWhen.equals = true;
        services.nix-cache-discovery.discovery.auto = true;
      };
    };
}
