{ pkgs, mmsg }:
pkgs.writeShellApplication {
  name = "obunny-timelock";
  runtimeInputs = [
    pkgs.python3
    pkgs.coreutils
    pkgs.systemd
    pkgs.util-linux
    pkgs.libnotify
  ];
  text = ''
    export OBUNNY_TIMELOCK_MMSG=${pkgs.lib.escapeShellArg mmsg}
    exec python3 ${./timelock.py}
  '';
}
