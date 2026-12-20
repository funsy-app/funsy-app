{
  description = "Funsy, which plays funscripts on your toys in sync with what you watch";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      sources = builtins.fromJSON (builtins.readFile ./nix/sources.json);
      forEach = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # None until Funsy's Promote workflow has written a release into
      # nix/sources.json.
      packages = forEach (
        pkgs:
        nixpkgs.lib.optionalAttrs (sources.version != null) rec {
          funsy = pkgs.callPackage ./nix/package.nix { inherit sources; };
          default = funsy;
        }
      );

      overlays.default = final: _prev: {
        funsy = final.callPackage ./nix/package.nix { inherit sources; };
      };

      nixosModules.default = import ./nix/module.nix self;
    };
}
