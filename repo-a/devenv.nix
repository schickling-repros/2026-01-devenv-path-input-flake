{ pkgs, inputs, ... }:
let
  generated = import (inputs.shared-lib + "/.devenv.flake.nix");
in
{
  packages = [
    pkgs.hello
    (builtins.seq generated pkgs.hello)
  ];
}
