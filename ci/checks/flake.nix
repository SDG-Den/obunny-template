{
  description = "Obunny template checks target";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  inputs.template.url = "path:../..";

  outputs =
    { self, nixpkgs, template }:
    {
      hydraJobs.x86_64-linux.full = template.checks.x86_64-linux.template;
    };
}
