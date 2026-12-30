{ self, ... }:
{
  flake.modules.nixos.applications-office-backend =
    { config, lib, pkgs, ... }:
    let
      cfg = config.ojuny.obunny.office;
      inherit (config.ojuny.obunny.office) defaults;
    in
    {
      options.ojuny.obunny.office.defaults = {
        text = lib.mkOption {
          type = lib.types.str;
          default = "libreoffice-writer.desktop";
        };
        word = lib.mkOption {
          type = lib.types.str;
          default = "libreoffice-writer.desktop";
        };
        spreadsheet = lib.mkOption {
          type = lib.types.str;
          default = "libreoffice-calc.desktop";
        };
        presentation = lib.mkOption {
          type = lib.types.str;
          default = "libreoffice-impress.desktop";
        };
        drawing = lib.mkOption {
          type = lib.types.str;
          default = "libreoffice-draw.desktop";
        };
      };

      config = lib.mkIf cfg.enable {
        environment.systemPackages = [
          pkgs.hunspellDicts.en_US
          pkgs.hunspellDicts.de_DE
        ];

        xdg.mime.enable = true;
        xdg.mime.defaultApplications = {
          "application/vnd.oasis.opendocument.text" = defaults.text;
          "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = defaults.word;
          "application/vnd.oasis.opendocument.spreadsheet" = defaults.spreadsheet;
          "application/vnd.oasis.opendocument.presentation" = defaults.presentation;
          "application/vnd.oasis.opendocument.graphics" = defaults.drawing;

          "application/vnd.oasis.opendocument.text-template" = "libreoffice-writer.desktop";
          "application/vnd.openxmlformats-officedocument.wordprocessingml.template" = "libreoffice-writer.desktop";
          "application/vnd.oasis.opendocument.spreadsheet-template" = "libreoffice-calc.desktop";
          "application/vnd.oasis.opendocument.presentation-template" = "libreoffice-impress.desktop";
          "application/vnd.oasis.opendocument.graphics-template" = "libreoffice-draw.desktop";
          "application/vnd.oasis.opendocument.formula" = "libreoffice-math.desktop";
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = "libreoffice-calc.desktop";
          "application/vnd.openxmlformats-officedocument.spreadsheetml.template" = "libreoffice-calc.desktop";
          "application/vnd.openxmlformats-officedocument.presentationml.presentation" = "libreoffice-impress.desktop";
          "application/vnd.openxmlformats-officedocument.presentationml.template" = "libreoffice-impress.desktop";
          "application/msword" = "libreoffice-writer.desktop";
          "application/vnd.ms-excel" = "libreoffice-calc.desktop";
          "application/vnd.ms-powerpoint" = "libreoffice-impress.desktop";
          "application/rtf" = "libreoffice-writer.desktop";
          "text/csv" = "libreoffice-calc.desktop";
        };
      };
    };
}
