/*
  @menu
  displayname = "Timelock";
  icon = "preferences-system-time-symbolic";
  order = 70;
  description = "Daily screen time and per-application limits";
  category = "02-Core";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.system-timelock =
    { ... }:
    {
      imports = [ self.modules.nixos.system-timelock-backend ];

      config = {
        # @option widget = "switch"; label = "Enable timelock"; group = "Limits";
        ojuny.obunny.timelock.enable = false;

        # @option widget = "spin"; label = "Daily screen time"; group = "Limits"; min = 15; max = 1440; step = 15; unit = "min";
        ojuny.obunny.timelock.dailyMinutes = 120;

        # @option widget = "table-list"; label = "Per-application limits"; group = "Limits"; columns = [ "appId" "minutes" ]; columnTypes = [ "str" "int" ]; firstValueEditable = true; description = "Application identifiers (Mango appid) and their daily minute limits. Time counts while the application is open, not only while focused.";
        ojuny.obunny.timelock.perApp = [ ];

        # @option widget = "dropdown"; label = "Strictness"; group = "Enforcement"; choices = [ "gentle" "balanced" "strict" ]; description = "gentle warns only, balanced warns and repeats, strict uses critical reminders. Limits never hard-close applications.";
        ojuny.obunny.timelock.strictness = "balanced";

        # @option widget = "spin"; label = "Warn before"; group = "Enforcement"; min = 0; max = 120; unit = "min";
        ojuny.obunny.timelock.warnBeforeMinutes = 10;

        # @option widget = "spin"; label = "Grace period"; group = "Enforcement"; min = 0; max = 60; unit = "min";
        ojuny.obunny.timelock.graceMinutes = 5;
      };
    };
}
