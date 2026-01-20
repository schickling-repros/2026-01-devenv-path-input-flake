{ pkgs, inputs, ... }:
{
  packages = [
    pkgs.hello
    inputs.shared-lib.packages.${pkgs.system}.default
  ];
}
