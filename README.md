public-config
=============

Various config files I want to keep synchronized between working environments. SHOULD NOT contain any proprietary code, OR any code that will be bundled with proprietary code.

Also contains various general-use scripts.

Installation instructions
-----------
You may get more out of these scripts if you "cherry-pick" them for individual features you want, especially if you already have your own set of config files that you typically use.

However, if you do not already have your own config files you'd like to preserve, you should be able to get essentially the same setup used by BatmanAoD by issuing the following commands on a Linux box. (Note: I've done this successfully several times in Linux, but only a few times with Cygwin, so Windows users may not get a working install out of the box.)
```
git clone https://github.com/BatmanAoD/public-config ~/public-config
~/public-config/install
```
The `install` script does **not** replace existing files, such as `~/.bashrc`, on its own.
Use `install --force` to replace them;
`mise` keeps the originals in `~/.local/state/mise/dotfiles-backups/`.

To install tools, use `install --tools`.
Most of them are managed by [`mise`](https://mise.jdx.dev),
as listed in `dotfiles/config/mise/config.toml`.

The `bashrc` file here assumes that `stderred` is installed in `/usr/lib/stderred`, which is a **shared** location (and therefore requires root permission, e.g. through `sudo`, for installation). Every time the `bashrc` file is loaded, if `stderred` is not found in the expected location, it will issue a warning that cites the URL of the `stderred` GitHub repo.

config files included directly
-----------
 * most rc files of the form ~/.<type> are in `dotfiles` as <type>,
    and files for `~/.config` are in `dotfiles/config`.
    The `[dotfiles]` table in `dotfiles/config/mise/config.toml` lists the links.
 * Various general-use scripts, which should be linked to in ~/bin; not
        exactly "config" files, but still used to configure a standardized
        working environment

config files to eventually re-write as generated code
-----------
 * crontab (how to generate programmatically?)
 * Nu config - use Nu to generate, then append customizations

other TODO items
-----------
 * use local variables in Bash functions!
 * file or set of files just containing variables for options that should be
   easy to change without digging through code and adjusting multiple things
   (e.g. setting primary editor to be Vim, Emacs, or Sublime)
 * Refactor .vimrc to give it some organization
