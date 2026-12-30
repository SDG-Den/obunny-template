{
  description = "Obunny template heavy test target";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  inputs.template.url = "path:../..";

  outputs =
    { self, nixpkgs, template }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      featureTest = import ../../tests/vm-features.nix {
        inherit pkgs;
        self = template;
      };
    in
    {
      checks.x86_64-linux.obunny-features-vm = featureTest;
      hydraJobs.x86_64-linux.full = featureTest;
    };
}
