# cmd — Nix Command Layer

A minimal Nix library for injecting commands into devShells.

## Quick Start

```nix
{
  description = "Test flake for cmd library";

  inputs.cmd.url = "github:lonerOrz/cmd";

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
        cmd.lib.withCommands (cmdConfig // {
          packages = [ pkgs.hello ];
        })
      );

      apps.${system} = (cmd.lib.mkCommands cmdConfig).apps;
    };
}
```

Then:

```bash
nix develop
build    # runs ./scripts/build.sh
```

---

## API

**withCommands** — Extend shell with commands

```nix
cmd.lib.withCommands {
  scriptsDir = ./scripts;
  commands = { deploy = ./ops/deploy.sh; };
  inline = { hello = ''echo "hello"''; };
  packages = [ pkgs.nodejs ];
}
```

Returns: `attrs` → pass to `mkShell`

---

**mkCommands** — Create command packages and apps

```nix
cmd.lib.mkCommands { scriptsDir = ./scripts; }
```

Returns: `{ packages, apps }`

---

## Configuration

| Option       | Type    | Description                             |
| ------------ | ------- | --------------------------------------- |
| `scriptsDir` | path    | Auto-discover `.sh` or executable files |
| `commands`   | attrset | Explicit `name -> path` mapping         |
| `inline`     | attrset | Inline shell code (use `''` quotes)     |
| `packages`   | list    | Extra packages for the shell            |

---

## When to Use

**Use cmd when:**

- You want reproducible dev commands
- You want `nix run` support

**Do not use cmd when:**

- You need task orchestration (use `just` or `make`)

---

## Notes

- Commands are binaries via `writeShellScriptBin`
- Arguments are forwarded as-is
- Conflict order: `inline` > `commands` > `scriptsDir`

---

Keep Nix declarative, keep scripts imperative.
