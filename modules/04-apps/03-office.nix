/*
  @menu
  displayname = "Office";
  icon = "x-office-document-symbolic";
  order = 30;
  description = "Office suite";
  category = "04-Apps";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.applications-office =
    { ... }:
    {
      config = {
        # @option widget = "switch"; label = "Office suite"; group = "Office"; description = "Install LibreOffice and make it available to the Obunny session.";
        ojuny.obunny.office.enable = true;
      };
    };
}
