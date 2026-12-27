# Goals

I want to make it easier to try out different shells. My rc file setup is under `dotfiles`. I've stuck with bash for nearly fifteen years because I have so much customization.

The key part of my customization is setting up a list of folders from which every file is sourced on bash startup. This is in the '.bashrc' itself. I want roughly equivalent logic for Nu, Fish, and Zsh.

I also want to share as much customization/code between shells as possible. I've started `sh.d` for files that can be read by any POSIX shell; right now I only have `env`, following the standard var-assignment syntax. But some functions or even aliases in my bash config could potentially be rewritten to be POSIX-compliant. Additionally, I've adopted `usage` for shell-completions, which should make it easier to standardize any custom completion logic.

Nu and possibly Fish make this more complicated, because they're intentionally not POSIX shells. I don't know if there's any way to make POSIX-style functions that can be automatically "translated" into Nu or Fish versions. One approach would be to convert useful functions into tiny scripts (in any of the shell languages) and use those instead, though that won't work for functions that are supposed to change the shell environment in some way. (See `bin/` for two existing utility scripts.)

# Approach

- Much of the existing Bash setup is organized by the Bash feature: aliases, functions, etc. This is not actually a useful organizational criterion. Start by reorganizing by "topic": editor, utility, and tool-specific (e.g. there's already some tool-specific setup, e.g. `fluvio`).
- A lot of the existing setup is old, and I haven't looked at it in a long time. Make a document (maybe a markdown table) summarizing every chunk of customization, e.g. "`set_title`: sets the terminal title".
- There are a lot of `TODO` notes. Summarize those in a separate section of the same document.
- Research options for sharing logic between shells, or at least between POSIX-compliant shells.
