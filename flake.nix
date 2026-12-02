{
  description = "skhd - simple hotkey daemon for macOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
      ];

      mkSkhd =
        pkgs:
        pkgs.stdenvNoCC.mkDerivation {
          pname = "skhd";
          version = "0.3.9";

          src = self;

          dontConfigure = true;

          buildPhase = ''
            runHook preBuild
            unset SDKROOT DEVELOPER_DIR MACOSX_DEPLOYMENT_TARGET
            HOME=$TMPDIR PATH=/usr/bin:/bin:/usr/sbin:/sbin make install
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            install -Dm755 bin/skhd $out/bin/skhd
            runHook postInstall
          '';

          meta = {
            description = "Simple hotkey daemon for macOS";
            homepage = "https://github.com/dracarys18/skhd";
            license = pkgs.lib.licenses.mit;
            platforms = pkgs.lib.platforms.darwin;
            mainProgram = "skhd";
          };
        };
    in
    {
      packages = nixpkgs.lib.genAttrs systems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = mkSkhd pkgs;
          skhd = mkSkhd pkgs;
        }
      );
    };
}
