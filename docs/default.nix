{ ... }: {
  perSystem =
    {
      pkgs,
      self',
      ...
    }:
    let
      kicanvas = pkgs.callPackage ./nix/kicanvas { };
      mkdocs-fetch-files-plugin = pkgs.callPackage ./nix/mkdocs-fetch-files { };
    in
    {
      packages.docs =
        pkgs.callPackage
          (
            {
              python3Packages,
              stdenvNoCC,
              mkdocs-fetch-files-plugin,
              hw,
              models,
              kicanvas,
            }:
            stdenvNoCC.mkDerivation {
              name = "alidade-docs";
              src = ./.;
              buildInputs = with python3Packages; [
                mkdocs
                mkdocs-material
                mkdocs-fetch-files-plugin
              ];
              buildPhase = ''
                mkdocs build
              '';
              installPhase = ''
                mkdir -p $out/share/alidade/html
                cp -r site/* $out/share/alidade/html
              '';
              env = {
                ALIDADE = "${
                  pkgs.symlinkJoin {
                    name = "alidade";
                    paths = [
                      hw
                      models
                    ];
                  }
                }/share/alidade";
                KICANVAS = "${kicanvas}";
              };
            }
          )
          {
            inherit (self'.packages) hw models;
            inherit kicanvas mkdocs-fetch-files-plugin;
          };
    };
}
