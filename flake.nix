{
  description = "Command injection library for Nix";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      # Library functions with pkgs already bound
      lib = {
        withCommands = import ./lib/withCommands.nix { inherit pkgs; };
        mkCommands = import ./lib/mkCommands.nix { inherit pkgs; };
        types = import ./lib/types.nix;
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.bash pkgs.coreutils ];
      };
    };
}
