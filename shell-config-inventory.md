# Shell configuration inventory

Every chunk of shell customization in this repository, by topic.
`private-config` is deliberately not covered, since this repository is public.

## How to read the "Uses" column

The number is the count of lines in `~/.bash_history` which invoke the name as a command, as of 2026-12-27.
Treat it as a rough lower bound:

- The history is capped (`HISTSIZE=65536`; the file has 65,566 lines) and has no timestamps, so the covered period is unknown.
- `HISTCONTROL=erasedups` removes repeated identical lines, so frequent commands are undercounted.
- Only typed commands appear.
  Functions called by other functions, hooks, or key bindings are marked "indirect".
- Parsing is heuristic (first word of each command segment).
  For wrappers such as `ls` or `cat`, the count is the number of times the command was typed.
- "n/a": not a command (settings, variables).

## At a glance

Heavily used: `edit` (5033), `cd` (3558), `cat` (1652), `ls` (969), `mv` (306), `up` (252), `cp` (241).

Custom features in regular use, which a new shell would need:

| Name | Uses |
|---|---|
| `edit` | 5033 |
| `cd` (`godir`) | 3558 |
| `up` | 252 |
| `rsub` (`global_repl`) | 110 |
| `absp` | 93 |
| `histin` / `histout` | 78 / 29 |
| `back` | 56 |
| `ll` | 54 |
| `:q` | 31 |
| `extract` | 19 |
| `lsplain` | 8 |

Everything else was typed at most twice, mostly never.

## Startup and loading

| Chunk | Summary | Uses |
|---|---|---|
| `bashrc` | Skips non-interactive shells and `SKIP_CUSTOM_CFG=true`; `umask 002`; sources `~/.sh.d`, `~/.bash.d`, then the `private-config` equivalents; prints a banner and the account name | n/a |
| `load_scripts` (`bashrc`) | Sources `source_first.*` in order, then all other files | indirect |
| `reload` (`bashrc`) | Drops all aliases and re-sources `.bashrc` | not counted |
| `profile` | Sources `sh.d`; sources `.bashrc` under Bash; OrbStack and Cargo setup | n/a |
| `zshrc` | Mostly generated `compinit` setup, history, yellow prompt, `fzf`, Cargo, `nomad` completion, magic-space. Does **not** read `sh.d` | n/a |

## Environment (`sh.d/env`)

| Chunk | Summary | Uses |
|---|---|---|
| `path_helper` | macOS base `PATH` | n/a |
| `ensure_on_path_if_exists` | Appends existing directories to `PATH` once, preserving hashed commands | indirect |
| `PATH` entries | `mise` shims, `~/bin`, Go, Yarn, Linuxbrew, `~/.local/bin`, Windsurf, Antigravity, `pnpm`, MacPorts | n/a |
| Tool setup | `EDITOR=vi`, `MANPATH`, `GOPATH`, Homebrew `shellenv`, Cargo, `nvm` | n/a |

## Platform bootstrap (`bash.d/source_first.0.bootstrap`, also used by `install`)

| Chunk | Summary | Uses |
|---|---|---|
| Platform flags | `WINDOWS`, `CYGWIN`, `WSL`, `LINUX_ANY`, `LINUX_NATIVE`, `MAC_OSX` | n/a |
| `check_if_native_linux` | Linux without SSH, VM, or WSL | indirect |
| `win_symlink` | `ln -s` replacement on Windows | indirect (`install`) |
| `pathgitconf` | Path format for Git config on Windows | indirect (`install`) |
| Identity | Known user names, `primary_HOME`, `toolsbld_path`, `stderred_path` | n/a |

## Tool management (`bash.d/source_first.1.mise`)

| Chunk | Summary | Uses |
|---|---|---|
| `mise activate` | Puts `mise` tools on `PATH` and applies `mise.toml` environments per directory | n/a |

## Shell behavior (`bash.d/source_first.1.shell`)

| Chunk | Summary | Uses |
|---|---|---|
| Config repo checks | Warns if `public-config` is missing or stale; defines `cfgd_git`; adds `~/bin` to `PATH` | indirect |
| Housekeeping | Removes an empty `~/Public`; prints an XKB reminder on native Linux; sets `sharedobj_ext` | n/a |
| History | Size 65536, `erasedups`, `histappend` | n/a |
| Options | `extglob`, `globstar`, `autocd`, vi mode, `ignoreeof`, `checkwinsize`, `checkhash`, job control | n/a |
| Readline | Case-insensitive completion, show all matches, magic-space | n/a |
| Variables | `PAGER=less`, `LESS`, `MANWIDTH=80`, `GIT_ASKPASS`, `TMP=~/tmp`, `RIPGREP_CONFIG_PATH` | n/a |

## Prompt (`bash.d/source_first.2.prompt`)

| Chunk | Summary | Uses |
|---|---|---|
| `add_prompt_command` | Appends to `PROMPT_COMMAND` without duplicates | indirect |
| Prompt | `starship` if present, else a colored `host\|dir>` | every prompt |
| `set_title` | Sets the terminal title to the Git repository name, else the directory name | every prompt |

## Completion

| Chunk | Summary | Uses |
|---|---|---|
| `source_first.3.completion` | `bash-completion`, `~/.completions`, `kubectl`, `jj` | n/a |
| `usage` | `usage` completion init; installs specs from `custom_completion_specs/` (`evans`, `jj-vine`) | n/a |

## Files and paths (`bash.d/source_first.4.files`)

Sourced early, because Bash expands aliases when a function is defined.

| Name | Summary | Uses |
|---|---|---|
| GNU utilities | Puts Homebrew GNU tools on `PATH` if `readlink` is not GNU | n/a |
| `sudo`, `xargs` | Allow aliases after these commands | 41, 23 |
| `expand` | Prints what an alias expands to (`echo` with alias expansion of the next word) | 0 |
| `cat` | `bat` if present, else `cat -v` | 1652 |
| `ls` | Adds `-F` and color | 969 |
| `mv`, `cp` | Ask before overwriting (`-i`) | 306, 241 |
| `find` | Follows symlinked arguments (`-H`) | 156 |
| `mkdir` | `-p` | 112 |
| `absp` / `abspath` | Absolute path, shortened to `~user`; Windows path under WSL | 93 / 0 |
| `less` | `$PAGER` | 66 |
| `ll` | `ls -lA` | 54 |
| `open` | Platform file opener (`xdg-open` etc.; native on macOS; none on Windows or WSL) | 45 |
| `extract` | Unpacks an archive based on its extension | 19 |
| `lsplain` | Bare file names | 8 |
| `p`, `more` | `$PAGER` | 2, 2 |
| `moer`, `mroe`, `mreo`, `meor`, `mero`, `mor`, `mo` | Typo aliases for `more` | 0 |
| `chomd` | Typo alias for `chmod` | 0 |
| `mdcat` | Plain `bat` for Markdown | 0 (used by startup notes) |
| `follow` | Clear, then `tail -F` from the start | 0 |
| `addpath` | Alias for `ensure_on_path_if_exists` | 0 |
| `tildepath` | Replaces a home directory prefix with `~user` | indirect |

## Navigation (`bash.d/navigation`)

| Name | Summary | Uses |
|---|---|---|
| `cd` (`godir`) | `pushd`, list the directory, update the project name | 3558 (`godir` itself: 0) |
| `up` | Go up N levels (`up 3`) | 252 |
| `back` | `popd` and list | 56 |
| `home` | `godir ~` | 0 |
| `down` | Undo the last `up` | 0 |
| `mkc` | `mkdir` and `cd` | 0 |
| `here_info` | Listing, used by `godir` and `back` | indirect (`here_info`: 1) |

## Editor (`bash.d/editor`)

| Name | Summary | Uses |
|---|---|---|
| `edit` | Open files in the preferred editor (`neovide`, `nvim-qt`, `gvim`, `code`, `vim`, `vi`) | 5033 |
| Editor detection | Sets `NEWWINDOW_EDIT_CMD`, `VISUAL`, `EDITOR`, `PEDITOR`, `EDOVER` | n/a |
| `edvar` | Edit a variable's value in the editor | 1 |

## Search and replace (`bash.d/search`)

| Name | Summary | Uses |
|---|---|---|
| `rsub`, `gr`, `global_repl` | Search and replace in many files (`fastmod`) | 110, 0, 0 |
| `findconflicts` | Find leftover conflict markers | 0 |

## Shell and history helpers (`bash.d/shell`)

| Name | Summary | Uses |
|---|---|---|
| `histin`, `histout` | Read or write history, optionally with another file | 78, 29 |
| `:q` | `exit` | 31 |
| `histeval`, `heval` | Expand `!` history references | 0 |

## Output (`bash.d/output`)

| Name | Summary | Uses |
|---|---|---|
| `say` | `echo` with color and style | indirect (banner, notes) |
| `highlight` | Color matches in a stream | 0 |

## Tool-specific

| Chunk | Summary | Uses |
|---|---|---|
| `git`: `gocfg`, `pullcfg`, `pushcfg` | Manage this repository | 0 |
| `git`: `dogegit` | `wow`, `such`, `very`, etc. as Git aliases | 0 |
| `homebrew` | Linuxbrew `shellenv` | n/a |
| `third-party` | `fzf`, AWS completion, optional Carapace, `eza`, `sccache` | n/a |
| `desktop` | `start_xwin` (Cygwin) | 0 |
| `startup_notes`: `print_notes`, `mknote`, `delnote` | Print `startup_notes/` in each new shell; add or remove notes | 0 (printing is indirect) |

## Other files

| Chunk | Summary | Uses |
|---|---|---|
| `inputrc` | vi mode, `operate-and-get-next` on `o`, `:q` cancels the line, `ESC ESC` completes | key bindings |
| `starship.toml` | Prompt configuration | n/a |
| `bin/clean-vim-undo` | Delete Vim undo files of deleted files | 0 |
| `bin/fileselect` | Symlink files into a temporary directory and open it | 0 |

## Apparent defects noticed while reading

Found by reading, not by running, except where noted.
None are fixed here.

| Where | Problem |
|---|---|
| `source_first.1.shell` | Staleness check runs `ls-LINUX_NATIVE` (presumably `ls-remote`) through `timeout`, which cannot run an alias |
| `source_first.1.shell` | `HOMEBIN` is not defined |
| `source_first.3.completion` | `set completion-ignore-case on` overwrites positional parameters |
| `sh.d/env` | `"${HOME}.antigravity/..."` lacks a `/`; `"$/opt/local/share/man"` has a stray `$`, so `MANPATH` grows |
| `sh.d/env` | `hash -l` is Bash-only; `zsh` reports `bad option: -l` (verified by running) |

## TODO notes

Summarized from all `TODO` and `XXX` comments in shell configuration, `install`, and `README.md`.

| Area | TODOs |
|---|---|
| Loading | Show version info; reload Windows environment; source `bootstrap` from `bash.d` instead of `bashrc`; locate the config via the bootstrap script instead of a user-name list |
| `sh.d/env` | Edit variables other than `PATH`; handle trailing slashes; enable prepend/remove without `eval`; port the Bash editor logic |
| Portability | Configure Nushell to use `sh.d` (`profile`); Nushell and Carapace (`install`) |
| Prompt | Try `bash-preexec`; make the `PROMPT_COMMAND` duplicate check robust; report the `starship` ordering bug |
| Editor | Cygwin/native Windows editor detection; fragile WSL check |
| Pager | Make Vim work as pager, and record what was wrong with it |
| Files | `open` via `xdg-open` and for files without extension or multiple files; `tildepath` with spaces in user names; choose `bat` theme automatically |
| Search | Interactive replace through Vim |
| Platform | Detect VNC/RDP, a running X server; check CAPS mapping |
| Tools | `atuin` with `ble.sh` |
| SSH | Is `ssh-agent` setup needed |
| Config repos | Treat `private-config` like `public-config` |
| `install` | Explain manual steps; skippable and configurable steps; persistent confirmation; force overwrite; dotfiles manager; other package managers and Homebrew; optional tools (`broot`, `zk`, `how2`, fonts, `starship`, `cargo-binstall`); Vim feature detection and Neovim independence; SSH key generation; Windows options; sandbox directory |
| `README.md` | `local` variables in functions; one file for easily changed options; reorganize `.vimrc`; sandbox `Makefile` |
