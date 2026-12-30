{ pkgs, allow, deny }:
let
  lib = pkgs.lib;
  chromiumPolicy = builtins.toJSON {
    URLAllowlist = allow;
    URLBlocklist = deny;
  };
  firefoxPolicies = {
    WebsiteFilter = {
      Block = deny;
      Exceptions = allow;
    };
  };
in
{
  inherit chromiumPolicy firefoxPolicies;
}
