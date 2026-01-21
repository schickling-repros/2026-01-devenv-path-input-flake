# Devenv path input + .devenv.flake.nix repro

## File tree

```
repo-a/
  devenv.yaml
  devenv.nix
  flake.nix
shared-lib/
  devenv.nix
  flake.nix
  # note: .devenv.flake.nix is missing (untracked)
```

## Steps

1. `cd shared-lib`
2. `devenv shell -- true` (generates `.devenv.flake.nix` locally)
3. `cd ../repo-a`
4. `devenv shell -- true`

## Expected

`devenv shell` in `repo-a` fails with an error similar to:

```
error: '/nix/store/<...>/shared-lib/.devenv.flake.nix' does not exist
```

## Notes

- The failure happens because `shared-lib` is a **git+file flake input** and
  `.devenv.flake.nix` is not tracked, so it is not present in the git snapshot.
- Adding a minimal tracked `.devenv.flake.nix` file to `shared-lib` resolves it.

## Files

repo-a/devenv.yaml
```
inputs:
  nixpkgs:
    url: github:NixOS/nixpkgs/nixos-unstable
  shared-lib:
    url: git+file:../?dir=shared-lib
```

repo-a/devenv.nix
```
{ pkgs, inputs, ... }:
{
  packages = [
    pkgs.hello
    inputs.shared-lib.packages.${pkgs.system}.default
  ];
}
```

repo-a/flake.nix
```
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
```

shared-lib/flake.nix
```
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
```

shared-lib/devenv.nix
```
{ pkgs, ... }:
{
  packages = [ pkgs.hello ];
}
```
