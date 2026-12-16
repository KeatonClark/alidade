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
                ALIDADE_HW = "${hw}/share/alidade";
                KICANVAS = "${kicanvas}";
              };
            }
          )
          {
            inherit (self'.packages) hw;
            inherit kicanvas mkdocs-fetch-files-plugin;
          };
    };
}
