{
  description = "Obunny template build target";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      generate-hw = pkgs.writeShellApplication {
        name = "generate-hw";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.gnused
          pkgs.nixos-facter
          pkgs.nixos-install-tools
          pkgs.python3
          pkgs.sudo
          pkgs.util-linux
        ];
        text = builtins.readFile ../../scripts/generate-hw.sh;
      };
    in
    {
      packages.x86_64-linux.generate-hw = generate-hw;
      hydraJobs.x86_64-linux.full = generate-hw;
    };
}
