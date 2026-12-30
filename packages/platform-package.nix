{ inputs, pkgs }:
let
  inherit (pkgs.stdenv.hostPlatform) system;
  mk =
    input: attr:
    if input ? packages && input.packages ? ${system} && input.packages.${system} ? ${attr} then
      input.packages.${system}.${attr}
    else
      input.packages.${system}.default;
in
{
  inherit mk;
}
