/*
  @menu
  displayname = "Office";
  icon = "x-office-document-symbolic";
  order = 30;
  description = "Office suite and document associations";
  category = "04-Apps";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.applications-office =
    { ... }:
    {
      imports = [ self.modules.nixos.applications-office-backend ];

      config = {
        # @option widget = "switch"; label = "Office suite"; group = "Office"; description = "Install LibreOffice and make it available to the Obunny session.";
        ojuny.obunny.office.enable = true;

        # @option widget = "dropdown"; label = "Text documents"; group = "Associations"; choices = [ "libreoffice-writer.desktop" "libreoffice-calc.desktop" "libreoffice-impress.desktop" "libreoffice-draw.desktop" ]; visibleWhen.path = "ojuny.obunny.office.enable"; visibleWhen.equals = true;
        ojuny.obunny.office.defaults.text = "libreoffice-writer.desktop";

        # @option widget = "dropdown"; label = "Word documents"; group = "Associations"; choices = [ "libreoffice-writer.desktop" "libreoffice-calc.desktop" "libreoffice-impress.desktop" "libreoffice-draw.desktop" ]; visibleWhen.path = "ojuny.obunny.office.enable"; visibleWhen.equals = true;
        ojuny.obunny.office.defaults.word = "libreoffice-writer.desktop";

        # @option widget = "dropdown"; label = "Spreadsheets"; group = "Associations"; choices = [ "libreoffice-writer.desktop" "libreoffice-calc.desktop" "libreoffice-impress.desktop" "libreoffice-draw.desktop" ]; visibleWhen.path = "ojuny.obunny.office.enable"; visibleWhen.equals = true;
        ojuny.obunny.office.defaults.spreadsheet = "libreoffice-calc.desktop";

        # @option widget = "dropdown"; label = "Presentations"; group = "Associations"; choices = [ "libreoffice-writer.desktop" "libreoffice-calc.desktop" "libreoffice-impress.desktop" "libreoffice-draw.desktop" ]; visibleWhen.path = "ojuny.obunny.office.enable"; visibleWhen.equals = true;
        ojuny.obunny.office.defaults.presentation = "libreoffice-impress.desktop";

        # @option widget = "dropdown"; label = "Drawings"; group = "Associations"; choices = [ "libreoffice-writer.desktop" "libreoffice-calc.desktop" "libreoffice-impress.desktop" "libreoffice-draw.desktop" ]; visibleWhen.path = "ojuny.obunny.office.enable"; visibleWhen.equals = true;
        ojuny.obunny.office.defaults.drawing = "libreoffice-draw.desktop";
      };
    };
}
