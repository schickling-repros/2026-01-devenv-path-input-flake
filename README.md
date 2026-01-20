# Devenv path input + .devenv.flake.nix repro

## File tree

```
repo-a/
  devenv.yaml
  devenv.nix
  flake.nix
shared-lib/
  flake.nix
  # note: .devenv.flake.nix is missing (untracked)
```

## Steps

1. `cd repo-a`
2. `devenv shell -- true`

## Expected

`devenv shell` fails with an error similar to:

```
error: '/nix/store/<...>/shared-lib/.devenv.flake.nix' does not exist
```

## Notes

- The failure happens because `shared-lib` is a **path flake input** and
  `.devenv.flake.nix` is not tracked, so it is not present in the flake snapshot.
- Adding a minimal tracked `.devenv.flake.nix` file to `shared-lib` resolves it.
