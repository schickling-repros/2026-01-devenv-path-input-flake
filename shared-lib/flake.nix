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
        # Mimic devenv's generated wrapper that is untracked (see README steps).
        _ = import ./.devenv.flake.nix;
      in
      {
        packages.default = pkgs.hello;
      }
    );
}
