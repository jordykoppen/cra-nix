{
  description = "Nix flake for Cra, the open-source macOS browser with Arc's spaces, pinned tabs and shortcuts";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        cra = pkgs.callPackage ./package.nix { };
        default = cra;
      });

      overlays.default = final: _prev: {
        cra = final.callPackage ./package.nix { };
      };
    };
}
