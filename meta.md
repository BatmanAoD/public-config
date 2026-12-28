## OS-specific stuff removed: commit `4bba758c`

In commit `4bba758c`, I removed:

- an `XModmap` file designed for the Ergo Sculpt
- config setup for PowerShell
- a script to launch-and-fork a non-forking executable from WSL
  (essentially, a fix/rewrite of `gvim.bat`)
- `alacritty` config

## Shell functions removed

Last present in commit `3bcf1c53`,
in `dotfiles/bash.d/source_first.4.files`:

- `swaptwo <a> <b>`: swap two files via a temporary file
- `fswap`: front end for `swaptwo`;
  with `--from <dir>` and `--to <dir>`, swap same-named files between two directories
- `contains <a> <b>`: check that no line is only in `<a>`, using `diff`
  (that is, `<b>` contains `<a>`, although the message claimed the opposite)

## Dot-counting argument of `up`

Last present in commit `3bcf1c53`,
in `dotfiles/bash.d/navigation`:
an argument that was not a number counted its characters,
so that `up ...` went up three levels.

## Editor support on Windows and WSL

Last present in commit `3bcf1c53`:

- on WSL, `DISPLAY=:0.0` was set in order to select a GUI editor,
  without checking for a running X server
- on Windows (`WINDIR` set), GUI editors were tried even without `DISPLAY`;
  Cygwin and native Windows editor detection had already been dropped

- in `dotfiles/bash.d/editor`: if the editor was a Windows program (under `/mnt/`),
  `edit` started it through `powershell.exe` (`wsl_batch`),
  with symlinked paths converted to Windows paths (`make_wsl_args`);
  see microsoft/WSL issues 4868 and 5811
- in `dotfiles/bash.d/source_first.4.files`: `is_symlink`,
  which checked whether a path or any of its parents was a symlink

## Generic open on Windows and WSL

Last present in commit `3bcf1c53`:

- `install` cloned [`wsl-open`](https://github.com/4U6U57/wsl-open) at `v2.2.1` into `~/ToolsBld`
  and linked it into `~/bin`
- `dotfiles/bash.d/source_first.4.files` aliased `open` to `wsl-open`,
  or else to `win-open`, which used `start` (Git Bash) or `wsl_batch start`
- `dotfiles/bash.d/source_first.1.shell` set `BROWSER=wsl-open` under WSL

Options for a replacement, as of 2026-12-27 (none tried on WSL):

- Microsoft has no built-in `open` or `xdg-open`
  ([feature request](https://github.com/microsoft/WSL/issues/8795) still open).
- No dependency: `explorer.exe "$(wslpath -w "$path")"` for files and directories,
  `explorer.exe "$url"` for URLs.
  `explorer.exe` [returns 1 even on success](https://github.com/microsoft/WSL/issues/6565).
- `powershell.exe /c start` also works,
  but parses its arguments again, so `&`, spaces, and quotes need extra quoting.
- `wslview` (from `wslu`) is not a safe choice:
  the [`wslutilities` organization](https://github.com/wslutilities) is archived.

## C++ helpers

Last present in commit `3bcf1c53`,
in `dotfiles/bash.d/c++`.
`projc++` defined the following, and registered itself so that `reload` restored them:

- `newclass <path>`: create a `.hpp` and `.cpp` pair for a class, `git add` and edit them
- `addhxx <path>`: add a `.hxx` implementation file, included from the header
- `catchtest <path>`: edit the Catch test of a class, or create one with `newcatch`
  under a `Test` directory
- `g++all <program> <source>...`: compile and link several translation units
  with `-std=c++14` and warnings enabled
- `findsrc`, `findcpp`, `findnontest`: list C++ files, sources, and non-test sources
- `cxxcheck`: run `clang-check -analyze` on non-test sources

## Directory listing aliases

Last present in commit `3bcf1c53`, in `dotfiles/bash.d/source_first.4.files`:

- `lsd`: print a `DIR:` header, `pwd`, and `ls -U` (now inlined in `here_info`)
- `cls`: `clear` three times, then `lsd`

## Editor shortcuts

Last present in commit `3bcf1c53`, in `dotfiles/bash.d/editor`:

- `e`, `ed`: aliases for `edit`
- `edvi`: edit `~/.vimrc*`
- `edrc`, `edal`, `edfx`, `edpriv`: edit the `source_first.*`, `aliases*`, `functions*`,
  or `private-config` files under `bash.d`, then `reload`
- `edfunc <name>`: edit a function of the current session in the editor, and source the result;
  for an unchanged function from an rc file, it was meant to edit that file instead

## Search helpers

Last present in commit `3bcf1c53`,
in `dotfiles/bash.d/search` and `dotfiles/ackrc`.

- `rs`: "recursive search"; `rg`, else `ack`
- `ack`: alias for `ack-grep` where only that name exists
- `global_repl` without `fastmod`:
  `rs -l` piped to `xargs perl -pi.bak_gr -E "s!<pattern>!<replacement>!g"`
- `gr_restore [<dir>]`, `rmbak_gr [<dir>]`: restore or delete the `*.bak_gr` backups
  (which `dotfiles/gitignore` ignored)
- `ackrc` added file types (`cmake`, `hxx`, `header`, `qt`, `cfg`, `pru`)
  and ignored `.idea` directories

## Shell helpers

Last present in commit `3bcf1c53`, in `dotfiles/bash.d`:

- `gmake`: alias for `gmake -s` (`shell`)
- `numthreads <PID>`: field 20 of `/proc/<PID>/stat`, Linux only (`shell`)
- `save_alias`, `save_function`: append the named definitions to `bash.d/aliases`
  or `bash.d/functions` (`--suffix <s>` selected another file);
  also spelled `save_func`, `savefunc`, `savealias`, `salias`, and others (`shell`)
- `toerr`: copy a pipe to `stderr`, exiting with the number of lines (`output`)
- `find_first_valid <command>...`: print the first available command (`editor`)
- `gvim.bat`: alias `gvim` to `gvim.bat` where only the latter exists,
  a Git Bash workaround (`editor`; see <https://stackoverflow.com/q/31167411/1858225>)

## Tool integrations

Last present in commit `3bcf1c53`.

- ANTLR (`dotfiles/bash.d/antlr`): if `/usr/local/lib/antlr-4.5-complete.jar` exists,
  add it to `CLASSPATH` and define `antlr4` and `grun` (`TestRig`)
- Fluvio (`dotfiles/bash.d/fluvio`): `flvd` built `fluvio-run` and ran the CLI
  from `~/personal/fluvio`; `FLUVIO_BUILD_LLD=lld-13`;
  `sh.d/env` added `~/.fluvio/bin` to `PATH`
- `asdf` (`dotfiles/bash.d/third-party`): source `~/.asdf/asdf.sh` and its completions
- `zoxide` (`dotfiles/bash.d/third-party`): `zoxide init bash`, with `cd` aliased to `z`
  and `__zoxide_z` redefined to move through `godir` and `back`
- `sshrc` (`dotfiles/bash.d/ssh`): `ssh_sshrc` concatenated rc files into `~/.sshrc`
  and called `sshrc`;
  commented-out code set up `be-root` (`ssh root@localhost`)
- i3: config in `OS_specific/Linux/i3_config`, linked by `install` to `~/.i3/config`;
  disabled aliases `qi`, `qwks`, `iwks`, `ic`, `qc` for `i3-msg` (`dotfiles/bash.d/desktop`)

## Preserving hashed paths

Last present in commit `3bcf1c53`, in `dotfiles/sh.d/env`.

`ensure_on_path_if_exists` saved the output of `hash -l`
and sourced it after changing `PATH`,
so that explicit `hash -p` entries survived.
These had been used to map GNU utilities (`hash -p "$(which g$util)" $util`)
until commit `a00e53f` switched to prepending Homebrew's directories to `PATH`.

## `ble.sh`

Last present in commit `3bcf1c53`, as notes only; it was never set up.

[`ble.sh`](https://github.com/akinomyoga/ble.sh) replaces Readline in Bash.
It was considered because `atuin` recommends it,
but it apparently did not respect `.inputrc`, which made it frustrating to use.

## Vim as a pager

Last present in commit `3bcf1c53`.

`dotfiles/bash.d/source_first.1.shell` set `PAGER` to `~/bin/vimpager` if it existed.
It also had a commented-out alternative, `PAGER='view -S ~/.vimpager'`,
disabled because it was annoying in practice; wanted were working colors,
and line numbers on by default.
`dotfiles/vimpagerrc` sourced `~/.vimrc`, set `nu`,
and mapped `Space` and `b` to page down and up, and `q` to close the buffer.

## Cygwin X server

Last present in commit `3bcf1c53`, in `dotfiles/bash.d/desktop`.

`start_xwin` (Cygwin only) ran `startxwin` unless an `XWin` process existed,
logging to a `/tmp/xwin_stdout_*` file,
and set `DISPLAY=localhost:0` once it was running.

## Workspaces

Last present in commit `3bcf1c53`, in `dotfiles/bash.d/workspaces`.

It set `WORKSPACEDIR=~/workspaces`.
It also held a commented-out `searchproj <type> <marker>`,
which defined a `go<name>` alias (`godir` to the project root)
for every directory under `$WORKSPACEDIR` containing the marker (e.g. `.git`).
The idea was to turn this into a script which writes a project list
(source directory, root, build command, VCS) for the shell to load,
instead of scanning at every shell start.

## PowerShell config

Last present in commit `3bcf1c53`,
in `dotfiles/profile.ps1`, `ps-aliases.csv` (UTF-16), and `dotfiles/powershell` (an older profile).

- PSReadLine in vi mode
- PsFzf: `Ctrl+t` to pick files, `Ctrl+r` to search history
- `posh-git` and `starship` prompt
- aliases `edit` (`neovide.exe`) and `rs` (`rg`), loaded with `Import-Alias`
- in the older profile, `universal_symlink <target> <link>`,
  using `New-Item -ItemType SymbolicLink`

`dotfiles/profile.ps1` now only activates `mise`.
`install.ps1` still installs the modules (`PSReadLine`, `PsFzf`, `posh-git`).

## Lazily defined functions

Last present in commit `3bcf1c53`.
A function which defines further functions (such as `projc++`) could register itself:

- in `functions_with_defs`, so that `defallfuncs` (`dotfiles/bash.d/shell`) defined all of them
- in `extraconfigcmds`, so that `reload` (`dotfiles/bashrc`) ran it again

## Hand-written symlinking in `install`

Last present in commit `3bcf1c53`.
`mise dot apply` replaced it,
using the `[dotfiles]` table in `dotfiles/config/mise/config.toml`.
The following behavior was not carried over:

- links for matching files in `~/private-config/dotfiles/`
- `~/.profile.ps1`
- a link to `plug.vim` in the Neovim configuration directory
  (Neovim finds it in `~/.vim` through `runtimepath`)
- `win_symlink` in `dotfiles/bash.d/source_first.0.bootstrap`,
  which created links on Windows with `mklink`

## YouCompleteMe and `coc`

Last present in commit `f414d78b`,
in `dotfiles/vimrc`, `dotfiles/vimrcpluglist`, and `dotfiles/ycm_extra_conf.py`.
These plugins provided completion and LSP support in Vim 8.
The configuration was old and broken when it was removed,
after the move to Neovim.

## `mero` and `mo`

Last present in commit `3bcf1c53`, in `dotfiles/bash.d/source_first.4.files`:
aliases for `$PAGER`, covering typos of `more`.

## `global_repl` and `gr`

Last present in commit `0476a5a7`, in `dotfiles/sh.d/rc.search`:
a wrapper around `fastmod` which accepted every match unless given `-i`.
`rsub` is now an alias for `fastmod`,
so it asks about each match unless given `--accept-all`,
and `-i` means `--ignore-case`.

## `umask 002`

Last present in commit `00ef8cdb`,
in `dotfiles/bashrc` and `dotfiles/zsh.d/source_first.0.bootstrap`.
It made new files group-writable.
On macOS, all normal accounts share the group `staff`.
Shells now keep the `umask` which they inherit.
