{ ... }: {
  perSystem =
    {
      pkgs,
      self',
      ...
    }:
    {
      packages.models = pkgs.callPackage (
        {
          stdenvNoCC,
          python3Packages,
          python3,
          freecad,
        }:
        stdenvNoCC.mkDerivation {
          name = "alidade-models";
          nativeBuildInputs =
            (with python3Packages; [
              kicad
              click
              sexpdata
              ezdxf
            ])
            ++ [
              freecad
            ];
          src = ./.;
          preBuild = ''
            export HOME=$(mktemp -d)
          '';
          makeFlags = ''
            ALIDADE_HW_OUTPUTS=${self'.packages.hw}
            PREFIX=$$out
          '';
        }
      ) { };
    };
}
