{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      devShells = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          haskellPackages = pkgs.haskell.packages.ghc910.override {
            overrides = self: _super: {
              botan-bindings = self.callCabal2nix "botan-bindings" ./botan-bindings {
                botan = pkgs.botan3;
              };
              botan-low = self.callCabal2nix "botan-low" ./botan-low { };
              botan = self.callCabal2nix "botan" ./botan { };
            };
          };
        in
        {
          default = haskellPackages.shellFor {
            packages = p: [
              p.botan-bindings
              p.botan-low
              p.botan
            ];
            doBenchmark = true;
            nativeBuildInputs = [
              pkgs.cabal-install
              pkgs.pkg-config
              pkgs.haskellPackages.stylish-haskell
              pkgs.haskellPackages.cabal-gild
            ];
            buildInputs = [ pkgs.botan3 ];
          };
        }
      );
    };
}
