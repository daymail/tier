{
  description = "Quickshell flake <tier>";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    quickshell = {
      url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;}{
      systems = [ "x86_64-linux" "aarch64-linux" ];
      perSystem = {pkgs, system, inputs', ...}:{
        devShells.default = pkgs.mkShell{
          nativeBuildInputs = with pkgs;[
            cmake ninja pkg-config clang-tools cmake-language-server gdb
          ];

          buildInputs = with pkgs;[
            inputs'.quickshell.packages.default qt6.qtbase qt6.qtdeclarative qt6.qtwayland
          ];

          shellHook = ''
            export QT_PLUGIN_PATH=${pkgs.qt6.qtbase}/${pkgs.qt6.qtbase.qtPluginPrefix}
            export QML2_IMPORT_PATH=${pkgs.qt6.qtdeclarative}/${pkgs.qt6.qtbase.qtQmlPrefix}
            echo "Quickshell"
            echo "LSP: clang, cmake-language-server, qmlls"
          '';
        };
      };
    };
}
