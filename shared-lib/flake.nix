{
  description = "shared-lib (path flake input for devenv repro)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        # Force evaluation of the generated wrapper (see README steps).
        generated = import ./.devenv.flake.nix;
      in
      {
        packages.default = builtins.seq generated pkgs.hello;
      }
    );
}
