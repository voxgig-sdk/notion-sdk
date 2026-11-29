# notion-cli

boru-driven command-line client **and** interactive REPL for the Notion
SDK. Each command line is parsed as a single [boru](https://github.com/boru-lang/boru)
expression and evaluated against the live API; run it with no arguments to drop
into a REPL. Built on `github.com/boru-lang/boru/eng/go` and
the sibling Go SDK at `../go`.

## Examples

```sh
# 1. Build a native binary (-> dist/<os>-<arch>/notion-cli)
make build

# 2. See usage (words, entities, env vars)
./notion-cli --help

# 3. Provide credentials once, via the environment
export NOTION_APIKEY=apikey_xxx

# 4. Each command line is ONE boru expression, run against the API:
./notion-cli load '{id:"example_id"}' database
./notion-cli update '{id:"example",properties:{}}' database

# 5. Override the API base URL for a single call
NOTION_BASE=https://api.example.com ./notion-cli load '{id:"example_id"}' database

# 6. No arguments -> interactive REPL
./notion-cli
notion> load {id:"example_id"} database
notion> /quit
```

> The rest of this guide follows the [Diátaxis](https://diataxis.fr) framework:
> a hands-on **Tutorial**, task-focused **How-to guides**, a factual
> **Reference**, and background **Explanation**.

## Tutorial: your first query in under a minute

1. **Build the binary.** From this `go-cli/` directory:

   ```sh
   make build          # -> dist/<os>-<arch>/notion-cli
   ```

2. **Set your API key** (read from the environment):

   ```sh
   export NOTION_APIKEY=apikey_xxx
   ```

3. **Run a query.** Evaluate an boru expression against the API (or run with no
   arguments to open the REPL):

   ```sh
   ./dist/*/notion-cli load '{id:"example_id"}' database
   ```

4. **Go interactive.** Run the binary with no arguments to open the REPL, then
   type `/help` for the word and entity lists and `/quit` to leave.

That is the whole loop: *build → set key → evaluate boru expressions*.

## How-to guides

### Load a single record

```sh
./notion-cli load '{id:"example_id"}' database
```

The query is a **match map** naming the record (`{id:"example_id"}`). Quote the map so your shell passes it through intact.

### Update a record

```sh
./notion-cli update '{id:"example",properties:{}}' database
```

The match map carries both the selector and the new field values; the updated
record is printed back.

### Authenticate and choose an environment

Configuration is read from the environment — nothing is written to disk:

```sh
export NOTION_APIKEY=apikey_xxx             # API key
export NOTION_BASE=https://api.example.com  # optional: override the API base URL
./notion-cli load '{id:"example_id"}' database
```

Both are injectable by a secrets vault, so the key never has to be typed inline.

### Explore interactively with the REPL

Run with no arguments to open a REPL (prompt `notion>`). Each line is
evaluated as its own boru expression:

```text
$ ./notion-cli
notion> load {id:"example_id"} database
notion> /help
notion> /quit
```

### Cross-compile release binaries

```sh
make build       # native binary for this machine
make build-all   # linux/darwin/windows x amd64/arm64, under dist/<os>-<arch>/
```

### Discover the available entities

`/help` in the REPL lists the entities a word runs on, as [Entities](#entities)
below does — this SDK exposes 2 entities.

### Install with go install

Once this module's release tag is on its repository, Go builds and installs the
binary without a clone:

```sh
go install github.com/voxgig-sdk/notion-sdk/go-cli@latest   # -> $(go env GOPATH)/bin/go-cli
```

The binary takes the module's last path element as its name, `go-cli`.

## Reference

### Words

The CLI registers these boru words, each bound to the SDK:

| Word     | Signatures                                    | Returns                        |
|----------|-----------------------------------------------|--------------------------------|
| `load`   | `load <entity>` · `load <query> <entity>`     | A single record                |
| `update` | `update <query> <entity>`                     | Update a record, return it     |

- `<entity>` is a bareword, auto-quoted as an boru atom (e.g. `database`).
- `<query>` is either a **Map** naming the record, or a **Scalar**, which is
  always wrapped as `{id:<value>}`.

### Environment variables

| Variable | Purpose |
|----------|---------|
| `NOTION_APIKEY` | API key sent with every request. |
| `NOTION_BASE` | Optional override of the API base URL. |

Unset variables fall back to the SDK's built-in defaults.

### CLI flags

- `--help` / `-h` — print usage (words, entities, env vars) and exit.

### REPL commands

Meta-commands use the `/` prefix (everything else on a line is evaluated as boru):

- `/quit` / `/q` / `/exit` — exit the REPL
- `/help` / `/h` / `/?`     — show the word list, entity list and meta commands

### Exit codes

| Code | Meaning |
|------|---------|
| `0` | Success (also the normal REPL exit). |
| `1` | Parse error, word-registration error, or an API/evaluation error. |

### Build targets

| Target | Result |
|--------|--------|
| `make build` | Native binary at `dist/<os>-<arch>/notion-cli`. |
| `make build-all` | linux/darwin/windows x amd64/arm64, each under its own `dist/<os>-<arch>/`. |
| `make clean` | Remove `dist/` and any stray binaries. |

### Entities

The entities a word runs on, each with its words:

| Entity | Words |
|--------|-------|
| `database` | `load`, `update` |
| `page` | `load`, `update` |

## Explanation

### Why boru?

The whole command line is one [boru](https://github.com/boru-lang/boru) expression,
not a fixed `verb --flag` grammar. That means the same binary works one-shot
(`./notion-cli <expr>`) and interactively (the REPL), and expressions compose the
same way in both. `load` / `update` are ordinary boru *words* bound to
the SDK — adding SDK operations is adding words, not re-parsing flags.

### How it is wired

`main.go` builds the SDK client (configured from the environment), creates an
boru registry, and `words.go` registers `load` / `update` as native
words that dispatch on the entity atom and call the sibling Go SDK at `../go`.
Results are unwrapped from their `Entity` wrappers to plain data before being
printed.

### How the SDK is resolved

`go.mod` requires `github.com/voxgig-sdk/notion-sdk/go` at `v0.0.1`, the SDK's own release
tag, with no `replace`, so `go install` and the Go module proxy can resolve it.
`make build` first writes a `go.work`, which git ignores, that replaces the SDK
with the sibling Go SDK at `../go`, so a local build reads the SDK
checkout instead of the release. The release tag of this module is cut
only once the SDK's own `v0.0.1` tag is on the repository.

### Output format

Each result value is printed as its boru string form (a JSON-like rendering of
the record or list of records). One-shot mode prints to stdout; errors go to
stderr with a non-zero exit code.

## Generated by

sdkgen `go-cli` target. See the target source under `.sdk/src/cmp/go-cli/` in
this repo, or upstream at
`github.com/voxgig/sdkgen/project/.sdk/src/cmp/go-cli/`.
