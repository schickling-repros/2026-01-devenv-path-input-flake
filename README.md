# Devenv path input + .devenv.flake.nix repro

## File tree

```
repo-a/
  devenv.yaml
  devenv.nix
  flake.nix
shared-lib/
  devenv.nix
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

- The failure happens because `shared-lib` is a **git+file input** (with
  `flake: false`) and `.devenv.flake.nix` is not tracked, so it is not present
  in the git snapshot.
- Adding a minimal tracked `.devenv.flake.nix` file to `shared-lib` resolves it.

## Files

repo-a/devenv.yaml
```
inputs:
  nixpkgs:
    url: github:NixOS/nixpkgs/nixos-unstable
  shared-lib:
    url: git+file:../?dir=shared-lib
    flake: false
```

repo-a/devenv.nix
```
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

shared-lib/devenv.nix
```
{ pkgs, ... }:
{
  packages = [ pkgs.hello ];
}
```
