{
  description = "Test flake for cmd library";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    cmd.url = "..";
  };

  outputs =
    {
      nixpkgs,
      cmd,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

      cmdConfig = {
        scriptsDir = ./scripts;
        inline = {
          greet = ''
            echo "Hello, $USER!"
          '';
        };
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell (
        cmd.lib.withCommands (
          cmdConfig
          // {
            packages = [ pkgs.hello ];
          }
        )
      );

      apps.${system} = (cmd.lib.mkCommands cmdConfig).apps;
    };
}
