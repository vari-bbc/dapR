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
        cli
        collapse
        data_table
        ggforce
        ggplot2
        limpa
        limma
        pals
        readxl
        rlang
        stringi
      ];

      Suggests = with pkgs.rPackages; [
        testthat
      ];

      rDevDeps = with pkgs.rPackages; [
        covr
        devtools
        htmltools
        pkgdown
        rhub
        roxygen2
        usethis
      ];

      devDeps = with pkgs; [
        checkbashisms
        html-tidy
        texlive.combined.scheme-basic
      ];

      # default package
      rBuildInputs = [ ];
      rPropagatedBuildInputs = [ LinkingTo Imports Suggests ];
      rNativeBuildInputs = with pkgs; [ ];

      R-package = pkgs.rPackages.buildRPackage {
        name = "R-package";
        src = self;
        nativeBuildInputs = rNativeBuildInputs;
        propagatedBuildInputs = [ rPropagatedBuildInputs ];
      };

    in {
      packages.default = R-package;
      devShells.default = pkgs.mkShell {
          inputsFrom = pkgs.lib.singleton R-package; # adds the package build inputs to the dev shell
          packages = pkgs.lib.singleton devDeps;     # development tools like LSPs go here
          shellHook =                                # location to install to test package
          ''
            mkdir -p "$PWD/.R"
            export R_LIBS_USER="$PWD/.R"
          '';
      };
    });
}
