{ ... }: {
  perSystem =
    {
      pkgs,
      system,
      self',
      ...
    }:
    let
      parse-kicad-results = pkgs.callPackage ./nix/parse-kicad-results { };
    in
    {
      packages.hw = pkgs.callPackage (
        {
          stdenvNoCC,
          python3Packages,
          ocamlPackages,
          freecad,
        }:
        stdenvNoCC.mkDerivation {
          name = "alidade-hw";
          src = ./.;
          buildInputs = [
            freecad
          ]
          ++ (with python3Packages; [
            kicad
            click
            sexpdata
            ezdxf
          ]);
          preBuild = ''
            export HOME=$(mktemp -d)
          '';
          makeFlags = ''
            PREFIX=$$out
          '';
        }

      ) { };

      checks.hw = pkgs.runCommand "hw-checks" { inherit parse-kicad-results; } ''
        touch $out
        ${parse-kicad-results}/bin/parse-kicad-results stats ${self'.packages.hw}/share/alidade/pcb/stats.json >> $out
        ${parse-kicad-results}/bin/parse-kicad-results drc ${self'.packages.hw}/share/alidade/pcb/drc.json >> $out
        ${parse-kicad-results}/bin/parse-kicad-results erc ${self'.packages.hw}/share/alidade/sch/erc.json >> $out
      '';
    };
}
