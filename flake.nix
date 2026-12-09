{
  description = "Flake to get R-package development environment";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # nixpkgs.url = "github:rstats-on-nix/nixpkgs/r-bioc-devel"; # for Bioconductor
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = nixpkgs.legacyPackages.${system};

      LinkingTo = with pkgs.rPackages; [
      ];

      Imports = with pkgs.rPackages; [
        AnnotationDbi
        callr
        cli
        collapse
        data_table
        ggforce
        ggplot2
        ggrepel
        glue
        limpa
        limma
        matrixStats
        pals
        pheatmap
        readxl
        rlang
        scales
        sgpv
        stringi
        yaml
      ];

      Suggests = with pkgs.rPackages; [
        testthat
        patchwork
        DT
        quarto
        org_Hs_eg_db
        writexl
      ];

      rDevDeps = with pkgs.rPackages; [
        covr
        devtools
        htmltools
        pkgdown
        roxygen2
        usethis
      ];

      devDeps = with pkgs; [
        air-formatter
        checkbashisms
        html-tidy
        texliveSmall
      ];

      # default package
      rPropagatedBuildInputs = LinkingTo ++ Imports ++ Suggests;

      R-package = pkgs.rPackages.buildRPackage {
        name = "R-package";
        src = self;
        propagatedBuildInputs = rPropagatedBuildInputs;
      };

    in {
      packages.default = R-package;
      devShells.default = pkgs.mkShell {
          inputsFrom = pkgs.lib.singleton R-package; # adds the package build inputs to the dev shell
          packages = pkgs.lib.singleton devDeps ++ rDevDeps;     # development tools like LSPs go here
          shellHook =                                # location to install to test package
          ''
            mkdir -p "$PWD/.R"
            export R_LIBS_USER="$PWD/.R"
          '';
      };
    });
}
