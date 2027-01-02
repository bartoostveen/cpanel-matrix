{
  description = "Simple Matrix webhook handler for cPanel notifications";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [
        inputs.treefmt-nix.flakeModule
      ];

      perSystem =
        { pkgs, self', ... }:

        let
          go = pkgs.go_1_27;
          buildGoModule = pkgs.buildGo127Module;
        in
        {
          treefmt = {
            programs.nixfmt.enable = true;
            programs.gofmt.enable = true;
          };

          checks = { inherit (self'.packages) default; };

          packages = {
            default = pkgs.callPackage ./package.nix {
              inherit
                buildGoModule
                ;
            };
            cpanel-matrix = self'.packages.default;
            static = self'.packages.default.overrideAttrs {
              GCO_ENABLED = 0;
              ldflags = [
                "-linkmode external"
                "-extldflags '-static -L${pkgs.glibc.static}/lib'"
              ];
            };
            towncrier-build = pkgs.writeShellApplication {
              name = "towncrier-build";
              runtimeInputs = [ pkgs.python314Packages.towncrier ];
              text = ''
                version=$(nix eval --raw .#default.version)
                towncrier build --version "$version" --yes "$@"
              '';
            };
            get-changelog = pkgs.writeShellApplication {
              name = "get-changelog";
              runtimeInputs = [
                pkgs.coreutils
                pkgs.git
              ];
              text = ''
                git diff HEAD~ HEAD -- CHANGELOG.md | grep '^[+]' | sed 's/^+//' | tail -n +3
              '';
            };
            tag-release = pkgs.writeShellApplication {
              name = "tag-release";
              runtimeInputs = [
                pkgs.git
                self'.packages.towncrier-build
              ];
              text = ''
                towncrier-build
                version=$(nix eval --raw .#default.version)
                git add .
                git commit -m "chore: Release $version"
                git tag "v$version" -m "Release $version"
                git show
              '';
            };
          };

          devShells.default = pkgs.mkShell {
            packages = [
              go
              pkgs.gopls
              pkgs.python314Packages.towncrier
              self'.packages.tag-release
            ];

            shellHook = ''
              export GOPATH=$PWD/.gopath
              export PATH=$GOPATH/bin:$PATH
              mkdir -p $GOPATH
              go telemetry off # This doesn't restore original state
            '';
          };
        };
    };
}
