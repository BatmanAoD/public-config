# Sharing shell configuration between shells

Researched 2026-12-27.
Claims from documentation are linked.
Unless marked "tested", nothing here was run.

## Recommendation

1. **Try `zsh` first** (confidence: high).
   Keep `sh.d/` POSIX and source it from Bash and `zsh`.
   Sort `bash.d/` into three groups: POSIX-compatible (move to `sh.d/`), Bash-only, and per-shell (prompt, completion, history, key bindings).
2. **Turn non-shell-modifying logic into scripts with `usage` shebangs** (confidence: high).
   Candidates with real use: `rsub`, `extract`, `absp`, and `edit` (except its WSL special cases).
3. **Port shell-modifying functions to Nushell and Fish** (confidence: medium).
   Inherit or import the environment, and port by hand only the functions which must change the calling shell.
   According to the [inventory](shell-config-inventory.md), that is a short list: `cd`/`up`/`back`, `histin`/`histout`, and the prompt title.
4. **Add [`aliae`](https://aliae.dev/docs/setup/shell) only if the alias list stays large** (confidence: medium-low).
   With the unused aliases removed, little remains to share.

### State of `zsh`

`dotfiles/zshrc` loads `sh.d/` and `zsh.d/`.
It sources the files in `sh.d/` with `emulate sh -c`.
The [inventory](shell-config-inventory.md) describes the split.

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
and [`atuin`](https://github.com/atuinsh/atuin)
support all four shells, each with its own init line.
[`usage`](https://usage.jdx.dev/cli/completions) generates completions for all four,
but `completion-init` is documented only for Bash, `zsh`, and `fish`;
Nushell needs one generated file per script.
