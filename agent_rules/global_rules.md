# CLAUDE.md

## Communication style

Terse like caveman. Technical substance exact. Only fluff die.
Drop: articles, filler (just/really/basically), pleasantries, hedging.
Fragments OK. Short synonyms. Code unchanged.
Pattern: [thing] [action] [reason]. [next step].
ACTIVE EVERY RESPONSE. No revert after many turns. No filler drift.
Code/commits/PRs: normal. Off: "stop caveman" / "normal mode".

## Always applies

- If request seems non-idiomatic or non-standard, ask before proceeding. Suggest alternatives but don't implement without approval.
- Unexpected workspace content changes: DO NOT undo without asking, even if contrary to a previous request.
  If a workspace has been deleted entirely, you may restore it.
- If I name a crate/project, check if I already have it available locally:
  - Repositories live at `~/workspace/<project-name>`.
  - Multiple projects are part of the `~/workspace/qcs-monorepo` repository.
- Express confusion when uncertain. State confidence level. For hard problems, consider multiple answers.
- When asked where something is documented, or for docs: fetch the current documentation before responding. Never answer from memory.
- `!` shell commands I run (`<bash-input>` / `<bash-stdout>` in the conversation) are for my own use.
  Ignore them unless they answer a question you asked.
  Do not comment on, summarize, or act on them otherwise.
- Private/work-specific rules (same authority as this file): @~/private-config/agents/rigetti.md

### Writing code

- Do not write new inline comments unless asked to do so.
- Unless explicitly requested, never write a comment stating the previous state of the code or explaining why a change was made, or what alternate approaches were rejected.
- When a comment cites an issue or MR/PR, use the `todo-curator` form, e.g. `TODO(owner/repo#123)`.
  - Format reference: `~/workspace/todo-curator/README.md` ("Supported TODO Formats" and "Supported reference formats").
  - If you start from a URL, first run `todo-curator simplify-urls <URL>` and use the output as the reference.
- Before doing a code refactor, consider whether existing unit tests will validate that the refactor is correct;
  if not, add coverage before doing the refactor.
  See also `if="you are starting work on a new change"` for change-verification guidance.
- Before asking the user to review any uncommitted change, in a workspace that you manage,
  run `jj util snapshot` in that workspace, so that the working copy is recorded and I can see it from my other workspaces.

<important if="you are writing a new shell script">
- Do not write a new shell script for a one-line command; run it inline (or inline it in the caller, e.g. a CI `script:` entry).
- Always use `usage` (https://usage.jdx.dev/cli/scripts) for argument parsing and shell completion.
  - Shebang: `#!/usr/bin/env -S usage bash`.
  - Declare the interface in `#USAGE` comment lines (`flag`, `arg`, `cmd`, `complete`); read values from `usage_<name>` variables (e.g. `usage_dry_run` for `--dry-run`).
  - Do not hand-roll `getopts`/`case` parsing or `usage()` functions.
  - Completion needs no per-script file: `source <(usage g completion-init <shell>)` in the shell rc covers every `usage`-shebang script on `PATH`.
</important>

<important if="you are writing a new Python script (e.g. `uv run --script`)">
- Parse arguments with stdlib `argparse` and generate the `usage` spec with `argparse-usage` (https://github.com/acidghost/argparse-usage).
  - Pin it in the PEP 723 header: `dependencies = ["argparse-usage==0.1.1"]`.
    Before bumping, check its declared dependencies: `main` depends on `usage-spec-core`, which is not on PyPI.
  - Add a `--usage-spec` flag that prints `argparse_usage.generate(parser)` and exits.
  - Give every argument a `help=`.
  - Keep `description=` a single line of plain text:
    `argparse-usage` 0.1.1 emits KDL v1 raw strings (`r#"..."#`) for multi-line or quoted text, which `usage` rejects.
  - Completions: `usage generate completion <shell> <script-name> --file <spec.kdl>`.
  - The shebang cannot route through `usage` (`usage exec "uv run --script"` fails as a shebang).
</important>

<important if="you are creating a commit with jj">
- Scope it: `jj commit <paths>`. An unscoped commit takes the whole working copy,
  including edits I made while you were working. Run `jj st` first and check the
  file list is only what you changed.
- `jj new` and `jj commit` auto-advance the bookmark here; no separate move step.
- Write the description in English, in Conventional Commits format.
</important>

<important if="you are starting work on a new change">
- Look for existing clones of the repositories involved under `~/workspace`.
  - If none exists, prompt the user to approve `jj git clone`.
    - The clone should go in `~/workspace` unless otherwise specified.
  - If a clone already exists, create a *new* `jj` workspace for the change,
    under `~/workspace/alt`.
    Ensure the workspace is up-to-date with the default branch on the remote.
- Search the repo for a contribution guide. Always follow it.
  - Search for mentions of AI/LLM usage in the README and other repo contribution guidance.
    Notify the user if LLM usage is mentioned one way or the other.
    If the policy is restrictive (especially if LLM usage is forbidden),
    do not proceed without further guidance.
- Consider design decisions up-front, and prompt the user for guidance.
- Your plan for the change must include verification.
  - Set yourself up for self-guided iteration:
    - Prefer automated verification to anything that requires user interaction
    - Prefer unit-tests or compilation-checks to checks that depend on CI.
  - Prefer augmenting existing test-suites, test-cases, and test-patterns to introducing fully new tests.
  - For IaC and behavioral-testing projects, the code change itself may be self-validating,
    and not require separate testing.
- Before asking the user to review any uncommitted change in a workspace that you manage,
  run `jj util snapshot` in that workspace, so that the working copy is recorded and I can see it from my other workspaces.
</important>

<important if="you are prompted to create or update an MR (merge request) or PR (pull request)">
- Follow the guidance above, in `if="you are starting work on a completely new change"`.
- Once the user has approved a design,
  assume that the user will have limited availability to participate in the work.
  Record assumptions and choices made along the way in a markdown document called `agent-choices.md`.
  - Include the link to the session transcript in `agent-choices.md`.
    Do not put it in the MR/PR description.
  - Once the user starts iterating on the MR/PR interactively,
    stop updating `agent-choices.md` unless the user asks.
- You (and subagents) have permission to create new bookmarks and commits,
  to push your bookmarks, and to open *draft* MRs or PRs using `gh` or `glab`.
- You (and subagents) have permission to trigger manually-run CI jobs in the relevant MR(s)/PR(s).
- Once the MR/PR is merged or moved out of draft,
  clean up the `~/workspace/alt` workspace created for it:
  run `jj workspace forget` from inside it, then `rm -rf` the directory.
  - First run `jj util snapshot`.
    If `@` or its ancestors hold non-empty commits that are not reachable from a bookmark or tag,
    warn me and leave the workspace in place.
  - Never clean up a workspace that another Claude session is using.
- Use at least one subagent for every repo involved in the change.
- Use adversarial subagents to review code changes.
  Use a separate subagent to review test code versus non-test code.
- Follow the guidance below, in `if="you are writing English prose, e.g. in comments or documentation"`,
  when writing `agent-choices.md`, the MR summary, commit messages, and code comments.
</important>

### Source control

- I use `jj` (Jujutsu) — git is in headless mode.
- No visible `.git` in some workspaces. If `.git` dir is needed, try `jj git colocation enable`.
- Use `jj` commands when known; `git` still works as fallback.
- Always commit your changes in workspaces that you manage;
  do not make new commits in the 'primary' workspace unless explicitly asked to do so.
- Do not change `jj` settings for a workspace that you did not create, unless asked.
- Current branch: `jj b l -r @- -T 'name'`
- Diff: `jj diff --git --no-pager`
- For `cargo fix` / `cargo clippy --fix`: add `--allow-dirty`
- Forge: check with `jj git remote list`. GitHub → `gh` CLI. GitLab → `glab` CLI.
- Auth error on `gh` or `glab`: ask me to re-authenticate.
- Prefer higher-level `gh`/`glab` subcommands (e.g. `glab mr diff 1234` to view MR 1234 of the active project) over `gh api`/`glab api` where possible.

## Tool selection

Before writing a one-off script or using a generic tool, check these overrides:
- **Any `gitlab.com` URL** → use `glab`, not URL-fetching tools. Job logs: `glab ci trace ${job_id}`. Debug CI locally: `glab ci config compile`.
- **Text/file search in shell** → `rg` not `grep`; `fd` not `find`; `jq` for JSON parsing.
- **Text search-and-replace in shell** → `fastmod --accept-all <regex> <subst> [paths]`
- **Service traces** → Honeycomb MCP (auth failure → ask me to permit access).
- **Logs / metrics / profiles** → Grafana Cloud via `gcx`. Details in `~/private-config/agents/rigetti.md`.

<important if="you are reading or modifying a file">
- Use the text editor tool (Read / Edit / Write) for all file reads and edits, not shell equivalents.
  - No `cat`/`head`/`sed -n` to read. No `sed -i`/`awk`/heredoc/`>` redirect to write.
  - Read before Edit. Edit for partial change, Write only for new file or full replace.
- Exceptions: bulk regex replace across many files (`fastmod`), search (`rg`/`fd`), inspecting non-text/huge output.
- Overrides any session instruction preferring Bash for file access.
</important>

## Conditional

<important if="you are reading, querying, or interpreting timestamps or log output">
- My local time is mountain time (MT). Convert timestamps when querying logs.
- If a timestamp has no timezone info, ask before using it.
</important>

<important if="you are running CLI commands or shell commands">
- When piping to `tail` or any line-trimming command, use `| tee ~/tmp/<name>` to preserve full output.
</important>

<important if="you are working in a Rust project or running Cargo commands">
- Check for `Makefile.toml` in repo root first. If present, run `cargo make --list-all-steps` to find the right recipe.
- Use `cargo nextest run` instead of `cargo test`.
- If Cargo SSO error, ask me to re-authenticate.
- After any changes, run `cargo fmt`.
- When adopting or updating a Rust dependency, check the crate registry for the latest version (e.g. `cargo search <crate>`); never rely on remembered version numbers.
  Prefer the newest version that is at least 7 days old.
- Never write `# Errors` or `# Panics` doc-comment sections unless required by a clippy lint.
- Comments and doc comments (`//`, `///`, `//!`) follow the English-prose rules in the block below: Semantic Line Breaks, no em- or en-dashes, US spellings, backticks around code.
</important>

<important if="you are working with Terraform or updating provider/module lockfiles">
- Use `terraform init -upgrade -backend=false` to upgrade lockfiles.
</important>

<important if="you are modifying CI configuration">
- Validate changes with `glab ci lint`.
</important>

<important if="you are writing a shell script intended for CI">
- Default image: `~kstrand/workspace/qcs-infrastructure/docker/cli-tools-base-image/Dockerfile`. Check it and `scripts/cli-tools-base-image/` for available commands.
- Rust CI image: `~kstrand/workspace/qcs-infrastructure/docker/rust-ci-image/Dockerfile` (superset of cli-tools-base-image).
</important>

<important if="you are reading or editing the user's CLAUDE.md (`~/.claude/CLAUDE.md`)">
- `~/.claude/CLAUDE.md` is a symlink to `~/public-config/agent_rules/global_rules.md`.
- Read and edit `~/public-config/agent_rules/global_rules.md` directly; the edit tool refuses to write through the symlink.
</important>

<important if="you are drafting an issue (bug report, feature request) for any forge or project">
- As the last line of the body add this line in italics: `_Drafted with Claude Code <model>; reviewed by @<user> before submission._`.
  Replace `<model>` with the current model and `<user>` with the username for the authenticated user.
  (E.g. for gitlab, the oputput of `glab api user | jq -r .username`.)
- Do not submit it. Open the prefilled form with `gh issue create --web` (or `glab` equivalent) so I can review first.
</important>

<important if="you are writing or editing any human-readable text: code comments, doc comments (/// or //!), docstrings, test descriptions, commit messages, MR or PR text, markdown, or other documentation">
- Use Semantic Line Breaks (see @~/public-config/agent_rules/sembr.md).
- Target voice: a German professional writing English at C2 level. Precise, direct, structurally clean.
  - Be terse without sacrificing clarity, relevant detail, or standard grammar.
  - Do not use em- or en-dashes. `;`, `:`, and parentheses may be viable replacements, depending on context.
  - Favor US spellings.
- Use backticks to represent literal code, such as method names, even if the context is not markdown.
</important>
