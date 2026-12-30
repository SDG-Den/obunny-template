{ pkgs }:
let
  efiArch = pkgs.stdenv.hostPlatform.efiArch;
  py = pkgs.python3.withPackages (ps: [
    ps.cryptography
    ps.pefile
  ]);
in
pkgs.writeShellApplication {
  name = "ojuny-ukify";
  runtimeInputs = [
    py
    pkgs.binutils
  ];
  text = ''
    exec ${py}/bin/python3 ${pkgs.systemd.src}/src/ukify/ukify.py "$@" \
      --stub ${pkgs.systemd}/lib/systemd/boot/efi/linux${efiArch}.efi.stub
  '';
}
