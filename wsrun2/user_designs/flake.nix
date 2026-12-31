{
  description = "FABulous FPGA development shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/26.11";
    flake-compat.url = "https://flakehub.com/f/edolstra/flake-compat/1.tar.gz";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-compat,
    }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      overlays.default = final: prev: {
        pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
          (python-final: python-prev: {
            fasm = python-final.callPackage ./fasm.nix { };
          })
        ];
      };

      devShells = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ self.overlays.default ];
          };
          python-env = (pkgs.python3.withPackages (ps: with ps; [ ps.fasm ]));
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              yosys
              nextpnr
              python-env
            ];
          };
        }
      );
    };
}
