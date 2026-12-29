# cra-nix

Nix flake for [Cra](https://crabrowser.app) (`crabrowser/cra`), the open-source macOS browser with Arc's spaces, pinned tabs and shortcuts.

Packages the official signed and notarized release archives:
- `Cra.zip` on `aarch64-darwin`
- `Cra-Intel.zip` on `x86_64-darwin`

## Quick build

```sh
nix build github:jordykoppen/cra-nix
```

## Usage

### `nix-darwin`

Add the flake input:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    cra.url = "github:jordykoppen/cra-nix";
  };
}
```

Then install either directly:

```nix
environment.systemPackages = [
  inputs.cra.packages.${pkgs.stdenv.hostPlatform.system}.default
];
```

Or via the overlay:

```nix
nixpkgs.overlays = [ inputs.cra.overlays.default ];
environment.systemPackages = [ pkgs.cra ];
```

### Home Manager

```nix
home.packages = [
  inputs.cra.packages.${pkgs.stdenv.hostPlatform.system}.default
];
```

## Updates

[`.github/workflows/bump-cra.yml`](.github/workflows/bump-cra.yml) checks `crabrowser/cra`'s latest release every hour and updates `version.json` directly from the release's `SHA256SUMS.txt`.

Because `/nix/store` is read-only, Sparkle's in-app updater cannot replace the installed bundle. Update Cra through Nix instead:

```sh
nix flake update cra
```

and rebuild your configuration. (If you prefer Sparkle self-updates, install via Homebrew Cask instead: `homebrew.casks = [ "cra" ];`.)
