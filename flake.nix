{
  description = "Venture, a Meta Quest emulator (official Linux release, patched for NixOS)";
 
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
 
  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f (import nixpkgs {
        inherit system;
        # steam-run is unfree; allow only it and the Steam files it is built from.
        config.allowUnfreePredicate = p:
          builtins.elem (nixpkgs.lib.getName p) [ "steam-run" "steam-unwrapped" ];
      }));
    in {
      packages = forAll (pkgs: rec {
        venture = pkgs.callPackage ./package.nix { };
        default = venture;
      });
    };
}