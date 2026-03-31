{ pkgs }:
args@{ scriptsDir ? null, commands ? null, inline ? null, ... }:
let
  # Remove command layer arguments to get the shell layer arguments
  shellArgs = builtins.removeAttrs args [ "scriptsDir" "commands" "inline" ];

  # Import mkCommands with pkgs already bound
  mkCommands = import ./mkCommands.nix { inherit pkgs; };

  # Build the commands
  cmds = mkCommands {
    inherit scriptsDir commands inline;
  };

  # Merge shell arguments with packages from cmds
  finalPackages = (shellArgs.packages or []) ++ cmds.packages;

  # Return the shell args with updated packages
in
  shellArgs // { packages = finalPackages; }
