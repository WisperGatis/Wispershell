{
  description = "Wispershell: a Material-style Quickshell desktop shell for Hyprland";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f {
        pkgs = nixpkgs.legacyPackages.${system};
        inherit system;
      });
    in
    {
      packages = forAllSystems ({ pkgs, system }:
        let
          wispershell = pkgs.stdenvNoCC.mkDerivation {
            pname = "wispershell";
            version = "0.0.1";
            src = ./.;
            nativeBuildInputs = [ pkgs.makeWrapper ];
            dontBuild = true;

            # The Quickshell config lives in ./quickshell once it exists.
            installPhase = ''
              runHook preInstall
              mkdir -p $out/share/wispershell $out/bin
              ${pkgs.lib.optionalString (builtins.pathExists ./quickshell) ''
                cp -r ${./quickshell}/. $out/share/wispershell/
              ''}
              makeWrapper ${pkgs.quickshell}/bin/quickshell $out/bin/wispershell \
                --add-flags "-p $out/share/wispershell"
              runHook postInstall
            '';

            meta = with pkgs.lib; {
              description = "Material-style Quickshell desktop shell for Hyprland";
              platforms = systems;
              mainProgram = "wispershell";
            };
          };
        in
        {
          inherit wispershell;
          default = wispershell;
        });

      devShells = forAllSystems ({ pkgs, ... }: {
        default = pkgs.mkShell {
          packages = [
            pkgs.quickshell
            pkgs.nil
            pkgs.nixfmt-rfc-style
          ];
        };
      });

      formatter = forAllSystems ({ pkgs, ... }: pkgs.nixfmt-rfc-style);
    };
}
