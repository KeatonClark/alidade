{
  description = "Alidade";
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs, ... }:
    let
      eachSystem = nixpkgs.lib.genAttrs [ "x86_64-linux" ];
    in
    {
      packages = eachSystem (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [
              (self: super: {
                mkdocs-fetch-files-plugin = super.callPackage ./nix/mkdocs-fetch-files { };
                kicanvas = super.callPackage ./nix/kicanvas { };
              })
            ];
          };
        in
        {
          hw = pkgs.callPackage ./hw { };
          docs = pkgs.callPackage ./docs { alidade-hw = self.packages.${system}.hw; };
          parse-kicad-results = pkgs.callPackage ./nix/parse-kicad-results { };
        }
      );

      formatter = eachSystem (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
