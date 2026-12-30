{ pkgs, distribution }:
let
  image =
    {
      debian = "docker.io/library/debian:12";
      ubuntu = "docker.io/library/ubuntu:24.04";
      fedora = "quay.io/fedora/fedora-toolbox:40";
      arch = "docker.io/library/archlinux:latest";
    }
    .${distribution};

  launcher = pkgs.writeShellScriptBin "obunny-terminal" ''
    set -eu
    container="obunny-sandbox-${distribution}"
    distrobox="${pkgs.distrobox}/bin/distrobox"
    if ! "$distrobox" list 2>/dev/null | grep -q "$container"; then
      "$distrobox" create --name "$container" --image ${image} --rootless --yes >/dev/null
    fi
    exec "$distrobox" enter "$container" -- /bin/bash
  '';
in
pkgs.runCommand "obunny-terminal-sandbox" { } ''
  mkdir -p $out/bin $out/share/applications
  install -m755 ${launcher}/bin/obunny-terminal $out/bin/obunny-terminal
  cat >$out/share/applications/obunny-terminal.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Obunny Terminal
Exec=obunny-terminal
Icon=utilities-terminal
Categories=System;TerminalEmulator;
EOF
''
