# namebridge

Suggest Blood API names for familiar TypeScript, Python, Rust and Go names that show up in `blood check` output.

People coming from those languages often write `.startsWith`, `JSON.stringify`, `len()`, or `.to_string()`. Blood 0.0.29 reports those as unknown-method (`dot_call`) or unknown-name (`unbound_name`) errors. `namebridge` reads that output and prints the verified Blood standard-library equivalent.

Independent project by Njølstad Digital. Not affiliated with or endorsed by Anomaly. Blood is named only to describe compatibility or subject matter.

Parse-error habit hints, such as `as` casts or `let mut`, are out of scope. Tools such as blood-preflight already cover some of those.

## What it does

- `check` runs `blood check` in a project, prints the compiler output, then adds suggestions for mapped unknown names and methods.
- `annotate` reads saved `blood check` text or JSON from a file or stdin and prints the same suggestions.
- `mappings` prints the mapping table for the pinned compiler.

Every mapping is checked by compiling a tiny Blood 0.0.29 probe that uses the suggested standard-library form. A mapping that cannot be compiled is not shipped.

## Requirements

- Blood 0.0.29
- Clang 16+ and `lld` (Blood's native linker)

This package uses only the Blood standard library.

## Install

```sh
git clone https://github.com/jnjolstad/namebridge.git
cd namebridge
blood build namebridge.main -o namebridge
```

## Quick start

From a Blood project pinned to 0.0.29:

```sh
./namebridge check --project /path/to/project
blood check > check.txt 2>&1
./namebridge annotate check.txt
./namebridge mappings
```

`check` exits with the compiler status: `0` when `blood check` succeeds, `1` when it fails, and `2` on usage or environment errors. `annotate` exits `0` when it finds no mapped names, `1` when it prints suggestions, and `2` on usage errors.

## Configuration

| Flag | Meaning |
|---|---|
| `--project DIR` | Project directory for `check`. Defaults to `$PWD` or `$CD`. |
| `--compiler PATH` | Compiler executable override. The compiler must report 0.0.29. |
| `--json` | Machine-readable suggestions or mapping table. |
| `-h`, `--help` | Show help. |

`annotate` reads stdin when `FILE` is omitted or `-`.

## Tests

```sh
blood check
blood test
blood lint
sh scripts/build.sh
```

The tests parse saved diagnostics, ignore parse-error output, compile one probe per mapping against Blood 0.0.29, and run `check` on live unknown-method and unknown-name programs.

## Limitations

- Tested with Blood 0.0.29 on Linux x86-64. Other Blood versions are not supported by this release.
- Suggestions cover unknown-name and unknown-method diagnostics. Parse errors, type errors, and unknown fields are left to the compiler.
- A mapping is a name hint, not a full rewrite. Some equivalents need different argument handling, such as `fails` on `.find` or a byte index for `.charAt`.
- Qualified names such as `JSON.stringify` are recovered from the diagnostic source line when the compiler reports only the root name `JSON`.
- Current-directory detection uses `$PWD` or `$CD`. Pass `--project` when those variables are unset.
- The compiler must already be installed. `namebridge` does not download toolchains.

## License

MIT. See [LICENSE](LICENSE).
