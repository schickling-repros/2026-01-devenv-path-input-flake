{
  description = "repo-a (devenv path input repro)";

  inputs = {
    devenv.url = "github:cachix/devenv";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    shared-lib.url = "path:../shared-lib";
  };

  outputs = { self, ... }: {
    packages = { };
  };
}
