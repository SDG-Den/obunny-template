{ self, ... }:
{
  flake.modules.nixos.applications-browser-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny.browser;
      policy = import ../../../packages/browser-policy.nix {
        inherit pkgs;
        allow = cfg.allow;
        deny = cfg.deny;
      };
    in
    {
      config = lib.mkIf cfg.enable {
        environment.etc."chromium/policies/managed/obunny.json".text = policy.chromiumPolicy;

        programs.firefox.enable = cfg.default == "firefox";
        programs.firefox.policies = lib.mkIf (cfg.default == "firefox") policy.firefoxPolicies;

        environment.systemPackages = lib.optional (cfg.default == "chromium") pkgs.chromium;
      };
    };
}
