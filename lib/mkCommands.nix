{ pkgs }:
{ scriptsDir ? null, commands ? null, inline ? null }:
let
  # Helper to create a command derivation from a script path
  mkCommandFromPath = name: path:
    pkgs.writeShellScriptBin name ''
      exec "${path}" "$@"
    '';

  # Helper to create a command derivation from inline shell code
  mkCommandFromCode = name: code:
    pkgs.writeShellScriptBin name ''
      #!/usr/bin/env bash
      ${code}
    '';

  # Process an attribute set of commands (name -> path) into a list of derivations.
  processCmdSet = attrSet:
    if attrSet == null then [] else
      builtins.map (name: mkCommandFromPath name (builtins.getAttr name attrSet)) (builtins.attrNames attrSet);

  # Process an attribute set of inline commands (name -> code) into a list of derivations.
  processInlineSet = attrSet:
    if attrSet == null then [] else
      builtins.map (name: mkCommandFromCode name (builtins.getAttr name attrSet)) (builtins.attrNames attrSet);

  # Process scriptsDir: auto-discover scripts and executables
  processScriptsDir = dir:
    if dir == null || ! builtins.pathExists dir then [] else
      let
        entries = builtins.readDir dir;
        # Include files that are either:
        # 1. Executable files (without .sh extension)
        # 2. Files ending with .sh
        scriptNames = builtins.filter (name:
          let
            fileType = entries.${name};
            isExecutable = fileType == "executable" || fileType == "symlink";
            isShellScript = builtins.match ".*\\.sh$" name != null;
          in
            isExecutable || isShellScript
        ) (builtins.attrNames entries);

        mkScriptCommand = name:
          let
            cmdName = builtins.replaceStrings [ ".sh" ] [ "" ] name;
            dirPath = dir.outPath or (builtins.unsafeDiscardStringContext (toString dir));
            scriptPath = "${dirPath}/${name}";
          in
            pkgs.writeShellScriptBin cmdName ''
              exec ${scriptPath} "$@"
            '';
      in
        builtins.map mkScriptCommand scriptNames;
in
{
  inherit (pkgs) lib;
  packages = (processScriptsDir scriptsDir) ++ (processCmdSet commands) ++ (processInlineSet inline);

  # Build apps for nix run support
  apps =
    let
      mkApp = name: pkg: {
        type = "app";
        program = "${pkg}/bin/${name}";
      };

      packagesToApps = pkgsList:
        builtins.listToAttrs (builtins.map (pkg: {
          name = pkg.name;
          value = mkApp pkg.name pkg;
        }) pkgsList);
    in
      packagesToApps ((processScriptsDir scriptsDir) ++ (processCmdSet commands) ++ (processInlineSet inline));
}
