# Type definitions for cmd library (documentation only)
#
# Usage:
#   let
#     pkgs = import nixpkgs { system = "x86_64-linux"; };
#     cmdLib = import ./lib { inherit pkgs; };
#   in
#   pkgs.mkShell (cmdLib.withCommands { ... })
#
# withCommands :: { scriptsDir ? null, commands ? null, inline ? null, packages ? [] } -> attrs
#   Returns attributes to be passed to mkShell
#
# mkCommands :: { pkgs, scriptsDir ? null, commands ? null, inline ? null } -> { packages, apps }
#   packages :: [ derivation ]  - Command derivations
#   apps :: { name -> { type, program } }  - Apps for nix run
#
# scriptsDir Rules:
#   - Files with .sh extension are included
#   - Executable files are included
#
# Conflict Resolution:
#   inline > commands > scriptsDir
#   Later definitions override earlier ones
{}
