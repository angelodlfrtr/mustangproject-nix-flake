{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        packages.default = pkgs.maven.buildMavenPackage {
          version = "2.23.0";
          pname = "mustangproject";

          src = pkgs.fetchFromGitHub {
            owner = "ZUGFeRD";
            repo = "mustangproject";
            rev = "core-2.23.0";
            hash = "sha256-c9bj0aPS49xEPWCe/0jtRTnRwrP4BXypCPvjn3+LGyU=";
          };

          mvnHash = "sha256-ekSgGKY3OMFAEM3bNByBXrU3tpbDcbJ0fmCTRz7NIkA=";

          nativeBuildInputs = with pkgs; [ makeWrapper ];

          installPhase = ''
            ls -lah Mustang-CLI/target/

            mkdir -p $out/bin $out/share/Mustang-CLI
            install -Dm644 Mustang-CLI/target/Mustang-CLI-2.22.1-SNAPSHOT.jar $out/share/Mustang-CLI

            makeWrapper ${pkgs.jre}/bin/java $out/bin/mustang-cli \
              --add-flags "-jar $out/share/Mustang-CLI/Mustang-CLI-2.22.1-SNAPSHOT.jar"
          '';
        };
      }
    );
}
