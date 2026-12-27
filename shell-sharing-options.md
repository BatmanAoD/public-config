# Sharing shell configuration between shells

Researched 2026-12-27.
Claims from documentation are linked.
Unless marked "tested", nothing here was run.

## Recommendation

1. **Try `zsh` first** (confidence: high).
   Keep `sh.d/` POSIX and source it from Bash and `zsh`.
   Sort `bash.d/` into three groups: POSIX-compatible (move to `sh.d/`), Bash-only, and per-shell (prompt, completion, history, key bindings).
2. **Do not translate everything to `fish` or Nushell** (confidence: medium).
   Inherit or import the environment, and port by hand only the functions which must change the calling shell.
   According to the [inventory](shell-config-inventory.md), that is a short list: `cd`/`up`/`back`, `histin`/`histout`, and the prompt title.
3. **Turn other logic into scripts with `usage` shebangs** (confidence: high).
   Candidates with real use: `rsub`, `extract`, `absp`, and `edit` (except its WSL special cases).
4. **Add [`aliae`](https://aliae.dev/docs/setup/shell) only if the alias list stays large** (confidence: medium-low).
   With the unused aliases removed, little remains to share.

### First step for `zsh`

```zsh
for f in ~/.sh.d/*(N) ~/private-config/sh.d/*(N); do
    emulate sh -c '. "$f"'
done
```

The loop itself is untested.
Sourcing `sh.d/env` through `emulate sh -c` was tested: `PATH` and `EDITOR` are set,
but `hash -l` fails twice with `bad option: -l`, so hashed paths are not preserved.
That line needs a portable replacement (or removal) first.

## Options

| Option | Shells | Shares | Does not share | Latest release |
|---|---|---|---|---|
| `zsh` [`emulate sh -c`](https://zsh.sourceforge.io/Doc/Release/Shell-Builtin-Commands.html) | Bash, `zsh` | Variables, aliases, POSIX functions | Bash-only syntax and builtins | built in |
| Environment inherited from a parent shell | all | Variables, `PATH` | Everything else | built in |
| [`aliae`](https://aliae.dev/docs/setup/shell) | Bash, `zsh`, `fish`, Nushell, PowerShell, others | Variables, `PATH`, aliases from one YAML file | Function bodies are not translated | v1.6.0, 2026-09 |
| [`mise`](https://mise.jdx.dev/environments/) | Bash, `zsh`, `fish`, Nushell | Variables, `PATH`; [`shell_alias`](https://mise.jdx.dev/shell-aliases.html) (not Nushell) | Functions | v2026.12.20 |
| [`direnv`](https://direnv.net/) | Bash, `zsh`, `fish`, Nushell | Per-directory variables | Aliases, functions | v2.38.2, 2026-10 |
| [`chezmoi` templates](https://www.chezmoi.io/user-guide/templating/) | any | Data used to generate per-shell files | Each syntax is still written by hand | v2.75.0, 2026-12 |
| [`toml-bombadil`](https://oknozor.github.io/toml-bombadil/) | any | Variable templating | Same as above | 4.2.0, 2025-04 |
| [`bass`](https://github.com/edc/bass) | `fish` | Environment changes from Bash commands | Functions | stale (last push 2023) |
| [`fenv`](https://github.com/oh-my-fish/plugin-foreign-env) | `fish` | Added or changed variables | Unset variables, functions | no releases; pushed 2026-07 |
| [`babelfish`](https://github.com/bouk/babelfish) | `fish` | Translates Bash, including functions | Incomplete (e.g. `$BASH_SOURCE`) | v1.2.0, 2023 |
| [`capture-foreign-env`](https://github.com/nushell/nu_scripts/tree/main/modules/capture-foreign-env) | Nushell | Changed variables | Functions | part of `nu_scripts` |
| [`bash-env`](https://github.com/tesujimath/bash-env-nushell) | Nushell | Variables, results of running functions | Function definitions | 0.19.0, 2026-07 |

There is no tool which reliably turns POSIX functions into Nushell functions.

## Loading a folder of files in each shell

| Shell | Mechanism | Differences which matter |
|---|---|---|
| `zsh` | Loop as above | [No word splitting](https://zsh.sourceforge.io/FAQ/zshfaq03.html); [unmatched globs are errors](https://zsh.sourceforge.io/Doc/Release/Expansion.html); [1-based arrays](https://zsh.sourceforge.io/Doc/Release/Parameters.html) outside `sh` emulation; `setopt` instead of `shopt`; [`bashcompinit`](https://zsh.sourceforge.io/Doc/Release/Completion-System.html) provides `complete` |
| `fish` | [`conf.d/*.fish`](https://fishshell.com/docs/current/language.html); autoloaded `functions/` | Cannot source POSIX files; [`alias` creates a function](https://fishshell.com/docs/current/cmds/alias.html); [`fish_add_path`](https://fishshell.com/docs/current/cmds/fish_add_path.html) |
| Nushell | [`autoload/` directories](https://www.nushell.sh/book/configuration.html) (`.nu` files, no subdirectories) | [`source` needs a parse-time constant](https://www.nushell.sh/book/how_nushell_code_gets_run.html), so no runtime loop; [`def --env`](https://www.nushell.sh/book/environment.html) to change the caller; [aliases wrap one command](https://www.nushell.sh/book/aliases.html) |

## Third-party tools

[`starship`](https://starship.rs/guide/), [`zoxide`](https://github.com/ajeetdsouza/zoxide),
[`atuin`](https://github.com/atuinsh/atuin), and [`carapace`](https://carapace-sh.github.io/carapace-bin/setup.html)
support all four shells, each with its own init line.
[`usage`](https://usage.jdx.dev/cli/completions) generates completions for all four,
but `completion-init` is documented only for Bash, `zsh`, and `fish`;
Nushell needs one generated file per script.

## Previous Nushell experience

Sources: comments in `dotfiles/profile` (including old revisions),
`startup_notes/shell_stuff.md`, and `BatmanAoD`'s activity in the Nushell issue trackers.
"Closed" reflects the tracker on 2026-12-27; no behavior was re-tested.
`nu` is not installed on this machine, although `wezterm.lua` and the iTerm2 settings still refer to it,
and no `config.nu` exists at the path noted in `bash.d/third-party`.

### Blockers recorded in this repository

| Issue | Recorded | Status |
|---|---|---|
| [No background tasks](https://github.com/nushell/nushell/issues/247) (workarounds: [`pueue` module](https://github.com/nushell/nu_scripts/blob/main/modules/background_task/README.md), [`job-security`](https://github.com/yshui/job-security)) | 2022, 2023 | Closed 2025-02; [further job control](https://github.com/nushell/nushell/issues/15193) was tracked separately |
| [Unwanted `...` expansion](https://github.com/nushell/nushell/issues/5196) (e.g. `go test ./...`) | 2022 | Closed 2023-07; BatmanAoD confirmed the fix, calling the problem "one of the blockers" |
| How to reuse the `sh` environment files | 2023 | Open TODO; see the options above |

The note "nushell has a variety of blockers for me" (2022) was replaced by "Nu issues" in 2023,
which lists only background tasks and awkward variable interpolation (`$"($env.HOME)/foobar"`).

### Friction reported upstream

| Topic | Issues | Status |
|---|---|---|
| Quoting, `~`, and globs behave inconsistently | [#4631](https://github.com/nushell/nushell/issues/4631), [#4205](https://github.com/nushell/nushell/issues/4205), [#9723](https://github.com/nushell/nushell/issues/9723), [#8170](https://github.com/nushell/nushell/issues/8170), [#10702](https://github.com/nushell/nushell/issues/10702) | All closed. In #9723 (2023-10), BatmanAoD still found `~` handling inconsistent |
| No `pushd` (relevant to `godir` and `back`) | [#4269](https://github.com/nushell/nushell/issues/4269) | Closed 2022-01. [`std/dirs`](https://www.nushell.sh/book/directory_stack.html) provides a stack (`dirs add`, `dirs drop`), but plain `cd` does not push onto it |
| Bypassing and expanding aliases | [#4100](https://github.com/nushell/nushell/issues/4100), [#5552](https://github.com/nushell/nushell/issues/5552) | Closed; fish-style abbreviations landed in [#18197](https://github.com/nushell/nushell/pull/18197) |
| External completions not available by default | [#5418](https://github.com/nushell/nushell/issues/5418) | Solved with `nu_scripts` completions |
| Confusing `use` versus `source` errors (Starship, Carapace setup) | [#5275](https://github.com/nushell/nushell/issues/5275) | Closed; BatmanAoD still found the message confusing in 2023-09 |
| Vi-mode keybindings undocumented | [reedline#382](https://github.com/nushell/reedline/issues/382) | Closed 2026-09 |
| Windows and WSL problems | [#5043](https://github.com/nushell/nushell/issues/5043), [#4914](https://github.com/nushell/nushell/issues/4914), [#5109](https://github.com/nushell/nushell/issues/5109) | Closed 2022 |

All blocker issues recorded in this repository are closed.
None of these sources records what caused the last return to Bash.
