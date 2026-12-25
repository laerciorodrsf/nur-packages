{
  description = "Personal Nix packages (NUR-style)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    systems = ["x86_64-linux" "aarch64-linux"];
    forAllSystems = nixpkgs.lib.genAttrs systems;
  in {
    overlays.default = final: prev: {
      helium = final.callPackage ./pkgs/helium.nix {};
      yandex-browser = final.callPackage ./pkgs/yandex-browser.nix {};
      hydralauncher = final.callPackage ./pkgs/hydralauncher.nix {};
    };

    packages = forAllSystems (system: let
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [self.overlays.default];
      };
    in
      {
        inherit (pkgs) helium hydralauncher;
        default = pkgs.helium;
      }
      // nixpkgs.lib.optionalAttrs (system == "x86_64-linux") {
        inherit (pkgs) yandex-browser;
      });
  };
}
