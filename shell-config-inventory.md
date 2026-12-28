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
| `rsub` | 110 |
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
| `bashrc` | Skips non-interactive shells and `SKIP_CUSTOM_CFG=true`; `umask 002`; loads `~/.sh.d` and `~/.bash.d`, then the `private-config` equivalents; prints entry and exit markers | n/a |
| Load order | `sh.d/env`, `sh.d/rc.0.*`, the shell's `source_first.*`, the other `sh.d/rc.*`, the shell's other files | indirect |
| `reload` (`sh.d/rc.shell`) | Drops all aliases and re-sources `.bashrc` or `.zshrc` | not counted |
| `profile` | Sources `sh.d` except `rc.*`; sources `.bashrc` under Bash; OrbStack and Cargo setup | n/a |
| `zshrc` | Like `bashrc`, with `~/.zsh.d` and `private-config/zsh.d`; shared files run under `emulate sh` | n/a |
| `zprofile` | Sources `sh.d` except `rc.*` for `zsh` login shells | n/a |

`sh.d/env` is POSIX.
The `sh.d/rc.*` files are shared by Bash and `zsh`,
and are not loaded by `sh`.

## Environment (`sh.d/env`)

| Chunk | Summary | Uses |
|---|---|---|
| `path_helper` | macOS base `PATH` | n/a |
| `ensure_on_path_if_exists` | Appends existing directories to `PATH` once | indirect |
| `PATH` entries | `mise` shims, `~/bin`, Go, Yarn, Linuxbrew, `~/.local/bin`, Windsurf, Antigravity, `pnpm`, MacPorts | n/a |
| GNU utilities | Puts Homebrew GNU tools on `PATH` if `readlink` is not GNU | n/a |
| Editor detection | Sets `NEWWINDOW_EDIT_CMD`, `VISUAL`, `EDITOR`, `PEDITOR`, `EDOVER`; no GUI editor over SSH | n/a |
| Tool setup | `MANPATH`, `GOPATH`, Homebrew `shellenv`, Cargo, `nvm` | n/a |

## Platform bootstrap (`sh.d/rc.0.host`, also used by `install`)

| Chunk | Summary | Uses |
|---|---|---|
| Platform flags | `WINDOWS`, `CYGWIN`, `WSL`, `LINUX_ANY`, `LINUX_NATIVE`, `MAC_OSX` | n/a |
| `check_if_native_linux` | Linux without SSH, VM, or WSL | indirect |
| `pathgitconf` | Path format for Git config on Windows | indirect (`install`) |
| Identity | Known user names, `primary_HOME`, `toolsbld_path`, `stderred_path` | n/a |

## Tool management (`bash.d/source_first.1.mise`)

| Chunk | Summary | Uses |
|---|---|---|
| `mise activate` | Puts `mise` tools on `PATH` and applies `mise.toml` environments per directory | n/a |

## Shell behavior (`sh.d/rc.1.settings`, `bash.d/source_first.1.shell`)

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
| `set_title` (`sh.d/rc.title`) | Sets the terminal title to the Git repository name, else the directory name | every prompt |

## Completion

| Chunk | Summary | Uses |
|---|---|---|
| `source_first.3.completion` | `bash-completion`, `~/.completions`, `kubectl`, `jj` | n/a |
| `usage` | `usage` completion init; installs specs from `custom_completion_specs/` (`evans`, `jj-vine`) | n/a |

## Files and paths (`sh.d/rc.2.files`)

Sourced early, because aliases are expanded when a function is defined.

| Name | Summary | Uses |
|---|---|---|
| `sudo`, `xargs` | Allow aliases after these commands | 41, 23 |
| `expand` | Prints what an alias expands to (`echo` with alias expansion of the next word) | 0 |
| `cat` | `bat` if present, else `cat -v` | 1652 |
| `ls` | Adds `-F` and color | 969 |
| `mv`, `cp` | Ask before overwriting (`-i`) | 306, 241 |
| `find` | Follows symlinked arguments (`-H`) | 156 |
| `mkdir` | `-p` | 112 |
| `absp` | Alias for the `abspath` script | 93 |
| `less` | `$PAGER` | 66 |
| `ll` | `ls -lA` | 54 |
| `open` | Platform file opener (`xdg-open` etc.; native on macOS; none on Windows or WSL) | 45 |
| `lsplain` | Bare file names | 8 |
| `p`, `more` | `$PAGER` | 2, 2 |
| `mdcat` | Plain `bat` for Markdown | 0 (used by startup notes) |
| `follow` | Clear, then `tail -F` from the start | 0 |
| `addpath` | Alias for `ensure_on_path_if_exists` | 0 |
| `tildepath` (`sh.d/rc.tildepath`) | Replaces a home directory prefix with `~user`; also used by `abspath` | indirect |

## Navigation (`sh.d/rc.navigation`)

| Name | Summary | Uses |
|---|---|---|
| `cd` (`godir`) | `pushd`, list the directory, update the project name | 3558 (`godir` itself: 0) |
| `up` | Go up N levels (`up 3`) | 252 |
| `back` | `popd` and list | 56 |
| `home` | `godir ~` | 0 |
| `down` | Undo the last `up` | 0 |
| `mkc` | `mkdir` and `cd` | 0 |
| `here_info` | Listing, used by `godir` and `back` | indirect (`here_info`: 1) |

## Editor (`sh.d/rc.editor`)

| Name | Summary | Uses |
|---|---|---|
| `edit` | Alias for the `edit` script | 5033 |
| `edvar` | Edit a variable's value in the editor | 1 |

## Search and replace (`sh.d/rc.search`)

| Name | Summary | Uses |
|---|---|---|
| `rsub` | Alias for `fastmod` | 110 |
| `findconflicts` | Find leftover conflict markers | 0 |

## Shell and history helpers (`sh.d/rc.shell`, `bash.d/shell`, `zsh.d/history`)

| Name | Summary | Uses |
|---|---|---|
| `histin`, `histout` | Read or write history, optionally with another file | 78, 29 |
| `:q` | `exit` | 31 |
| `histeval`, `heval` | Expand `!` history references (Bash only) | 0 |

## Typo aliases (`bash.d/typos`)

Bash only; `zsh` has spelling correction instead.

| Name | Summary | Uses |
|---|---|---|
| `moer`, `mroe`, `mreo`, `meor`, `mor` | Typo aliases for `more` | 0 |
| `chomd` | Typo alias for `chmod` | 0 |

## Output (`sh.d/rc.output`)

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
| `third-party` | `fzf`; AWS and `nvm` completion in Bash | n/a |
| `rc.tools` | `eza`, `sccache` | n/a |
| `startup_notes`: `print_notes`, `mknote`, `delnote` | Print `startup_notes/` in each new shell and the account name on each load; add or remove notes | 0 (printing is indirect) |

## `zsh` only (`zsh.d`)

| Chunk | Summary |
|---|---|
| `source_first.0.bootstrap` | `umask`, history, shell options, spelling correction |
| `source_first.1.keys` | vi mode and the key bindings from `inputrc` |
| `source_first.1.mise`, `source_first.2.prompt` | `mise activate`; `starship`, else a colored prompt; `set_title` hook |
| `source_first.3.completion` | `compinit`, `bashcompinit`, and tool completions |
| `help`, `third-party` | `run-help`; `fzf` |
| `zz_hints` | `zsh-autosuggestions` and `zsh-syntax-highlighting`, sourced last |

## Other files

| Chunk | Summary | Uses |
|---|---|---|
| `inputrc` | vi mode, `operate-and-get-next` on `o`, `:q` cancels the line, `ESC ESC` completes | key bindings |
| `config/starship.toml` | Prompt configuration | n/a |
| `bin/clean-vim-undo` | Delete Vim undo files of deleted files | 0 |
| `bin/abspath` | Absolute paths, shortened to `~user`; Windows paths under WSL and Cygwin | as `absp` |
| `bin/edit` | Open files in the preferred editor (`neovide`, `nvim-qt`, `gvim`, `code`, `vim`, `vi`) | as `edit` |
| `bin/extract` | Unpacks an archive based on its extension | 19 |
| `bin/fileselect` | Symlink files into a temporary directory and open it | 0 |

## TODO notes

Summarized from all `TODO` and `XXX` comments in shell configuration, `install`, and `README.md`.

| Area | TODOs |
|---|---|
| Loading | Show version info; reload Windows environment; locate the config via the bootstrap script instead of a user-name list |
| `sh.d/env` | Edit variables other than `PATH`; handle trailing slashes; enable prepend/remove without `eval` |
| Portability | Configure Nushell to use `sh.d` (`profile`); Nushell (`install`) |
| Prompt | Drop the `starship` init workaround once it handles an array `PROMPT_COMMAND` (starship/starship#6962) |
| Files | `open` via `xdg-open` and for files without extension or multiple files; `tildepath` with spaces in user names; choose `bat` theme automatically |
| Platform | Detect VNC/RDP, a running X server; check CAPS mapping |
| Tools | Try `atuin` again |
| SSH | Is `ssh-agent` setup needed |
| `install` | Explain manual steps; skippable and configurable steps; persistent confirmation; optional tools (`broot`, `zk`, `how2`); Vim feature detection and Neovim independence; SSH key generation; Windows options; sandbox directory |
| `README.md` | `local` variables in functions; one file for easily changed options; reorganize `.vimrc` |
