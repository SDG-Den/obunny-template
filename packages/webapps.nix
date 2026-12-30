{ pkgs, webapps, browser }:
let
  lib = pkgs.lib;
  browserExe =
    if browser == "chromium" then "${pkgs.chromium}/bin/chromium"
    else "${pkgs.firefox}/bin/firefox";

  wrapper = app: pkgs.writeShellScriptBin "obunny-webapp-${app.id}" ''
    exec ${browserExe} --app=${lib.escapeShellArg app.url}
  '';

  desktopFile = app: ''
    [Desktop Entry]
    Type=Application
    Name=${app.name}
    Exec=obunny-webapp-${app.id}
    Icon=web-browser
    Categories=Network;WebBrowser;
  '';
in
pkgs.runCommand "obunny-webapps" { } ''
  mkdir -p $out/bin $out/share/applications
  ${lib.concatMapStrings (app: ''
    install -m755 ${wrapper app}/bin/obunny-webapp-${app.id} $out/bin/obunny-webapp-${app.id}
    cat >$out/share/applications/ojuny-webapp-${app.id}.desktop <<'EOF'
${desktopFile app}EOF
  '') webapps}
''
