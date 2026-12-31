# claude-code-settings — Agent operations

This repo manages Claude Code settings across User and Project scopes, with provenance tracking for items adopted from external repos. Most changes happen through Claude Code or agent sessions. The conventions below codify what's converged on so far. Read these before making changes.

## Repo at a glance

- `user/{shared,mac,linux}/`. User-scope settings, symlinked into `~/.claude/` by `./install.sh`.
- `user/shared/plugins/`. Declared plugins, installed with the command `install.sh` prints. Not symlinked. See `docs/PROVENANCE.md` § "Declaring plugins".
- `user/shared/mcp/`. Declared MCP servers, registered via `claude mcp add`. Not symlinked. Secrets (API keys) stay in machine-local `~/.claude.json` and never enter this repo. Read `user/shared/mcp/README.md` before adding a server: a server that signs in with OAuth stays a claude.ai connector and is not declared here (ADR 0125).
- `claude-ai/skills/`. Declared claude.ai skills, uploaded by hand and synced back into Claude Code. Not symlinked. See `claude-ai/README.md`. `korean-review` holds a copy of `user/shared/rules/korean-writing.md` in its `SKILL.md`. A change to that rule means making the same change in the copy and uploading `korean-review` again. Uploading is the only step that is the user's: build the zip yourself, send it to the user, and run `bin/check-machine` once they say it is uploaded. `claude-ai/instructions.md` holds the personal instructions the user pastes into claude.ai. After changing it, ask the user to paste it again.
- `cloud/`. Puts the global instructions into cloud sessions. `environment-setup.sh` is pasted into a cloud environment by hand, and `install.sh` there copies the files it lists from `user/shared/`. After changing `environment-setup.sh`, ask the user to paste it again. See `cloud/README.md` (ADR 0196).
- `.claude/skills/`. Project-scope skills, `check-updates` and `process-suggestions`. Only active when working in this repo.
- `.claude/settings.json`, `.claude/hooks/`. Project-scope config. A `Stop` hook runs `bin/check-integrity` when a session here ends and asks Claude to fix any errors before stopping. A `SessionStart` hook reports how many suggestions wait in `inbox/`. Only active in this repo.
- `project-templates/`. Templates copied into a project once by `bin/apply-template`. In a session, the user-scope skill `apply-project-template` runs it, and a `SessionStart` hook (`user/shared/hooks/suggest-project-template.py`) tells Claude when a directory looks like a new project (ADR 0097).
- `.eval-work/`. Skill drafts and eval workspaces, kept here because the session scratchpad gets cleaned and a draft under `user/shared/skills` would already be live. Gitignored and machine-local. Create it with `mkdir .eval-work`. Nothing in it is needed to reproduce a machine (ADR 0175).
- `STATUS.md`. What works now, what is left to do, and recent work, in the form `user/shared/rules/status-file.md` sets (ADR 0191).
- `inbox/`. Suggestions that sessions in other projects leave for this repo through the user-scope skill `suggest-setting` and `bin/suggest-setting`. Gitignored and machine-local. The `process-suggestions` skill handles them when the user asks (ADR 0098).
- `bin/adopt`, `bin/re-pin`, `bin/sources-index`, `bin/check-updates`. Provenance tooling. JSON sidecars plus an auto-generated `SOURCES.md`. Anything taken from another repo comes in through `bin/adopt`, never by hand, and `bin/re-pin` moves the pin of an item already recorded. Read `docs/PROVENANCE.md` before running either.
- `bin/check-integrity`. Static validation. Catches items whose dependencies were never adopted. Complements `check-updates` (freshness) with a function check.
- `bin/check-machine`. Compares this machine with what the repo owns and declares. A run with no errors is the definition of a reproduced machine. Run it after setting up a machine, after adding or removing a plugin or MCP server declaration, and after a claude.ai skill is uploaded. No hook runs it, because its result differs per machine.
- `evals/`. Runs fixed tasks with and without parts of the user-scope settings, to judge whether each part still changes behavior on a given model. Run it when a new model ships. It spends the subscription's usage limit, so it never runs from a hook. See `evals/README.md`. Its `probe` command runs one session in a given directory, the way to check what a project template's settings allow.
- `README.md`. What a person reads first: setup, changing a setting, using a template. Details go in `docs/` (ADR 0210).
- `docs/PROVENANCE.md`. How to adopt an item, declare a plugin or MCP server, and move a pin, plus the sidecar schema and edge cases.
- `docs/adr/`. Architecture Decision Records for this repo's own operational decisions.
- `docs/research/`. Research done to decide whether to change a setting, with a source for each claim. The ADR that makes the decision points to its file (ADR 0171).

## Scope

The goal is reproduction: a new machine or a cloud session reaches the same Claude Code environment from this repo and its docs alone. Classify anything new by this rule:

1. A setting file a person writes, holding no secret, is **owned**: it lives here and `install.sh` symlinks it. A kind of path `install.sh` does not link yet also goes into `list_owned_links` in `lib/common.sh`, the list `install.sh`, `uninstall.sh`, and `bin/check-machine` all read.
2. Anything a command creates on the machine is **declared**: record the item together with the command that creates it. A plugin goes in `user/shared/plugins/`, an MCP server in `user/shared/mcp/`, and any other tool in `docs/machine-setup.md`.
3. State that Claude Code or the account writes, and every secret value, is **out of scope**.

`docs/scope.md` lists every item's level. Update it when an item's level changes. `GLOSSARY.md` defines the terms. This repo covers Claude Code, on a machine and in cloud sessions, plus the claude.ai skills under `claude-ai/skills/`, which sync into Claude Code, and the claude.ai personal instructions in `claude-ai/instructions.md`.

## Record a decision

This section applies here in place of `user/shared/rules/adr.md` (ADR 0213). Record an ADR in `docs/adr/` for **every** change to this repo. The user wants a complete history of decision records, not a selective log. When in doubt, write one. Never delete an ADR, even one the code no longer follows and even where the `domain-modeling` skill says to. When a decision changes, write a new ADR and name in it the number of the ADR it replaces (ADR 0166). The one exception is a commit that changes only `STATUS.md`, which gets no ADR (ADR 0191). Scale the depth to the decision: a trivial change gets a one-line ADR, a consequential one gets the optional sections below.

Steps:

1. Pick the next sequential number: `docs/adr/NNNN-slug.md`.
2. Write a short title and a 1-3 sentence summary (what was decided and why). Add the optional sections Status, Considered Options, and Consequences only when they add genuine value.
3. Commit with the change it documents.

## Guardrails

- **Commit per ADR.** When the work one ADR covers is finished and `bin/check-integrity` is clean, commit it without asking. Stage only that work's files, with the `STATUS.md` update in the same commit (ADR 0215). A commit that changes only `STATUS.md` needs no asking either.
- **This repo is public.** An ADR, a commit message, or a file here states the setting's problem in its own terms and keeps the names, paths, and code of other projects out.
- **`/teach` runs outside this repo.** Its learning records would mix with the settings and need an ADR for every change. The skill uses the directory it runs in, so ask the user to start it in a directory elsewhere.
- **`./install.sh` needs explicit confirmation.** It backs up existing `~/.claude/` content (including `skills/`, which the user has many of) before symlinking. Always explain the impact and confirm before running.
- **No `git config` changes** through tooling, including `--set-upstream`. The user manages remote configuration themselves.
- **No `git push` without an explicit request.**
- **Run `tests/run.sh` after changing anything under `bin/`, `lib/`, `cloud/`, or `user/shared/hooks/`.** It exercises the tools against a fake upstream in a temp dir and touches nothing real. Add a check there for each behavior you add or fix.
- **Dependencies stay minimal**: Python 3 stdlib + bash 3.2 only. Don't introduce `yq`, `PyYAML`, `jq`, or other external deps.
- **Provenance lives in sidecars only.** Never inline in `SKILL.md`, agent, command, or `CLAUDE.md` frontmatter. Those files load into Claude's context when invoked, so embedded metadata becomes context noise.
- **Two `plugins/` directories. Don't confuse them.** `~/.claude/plugins/` is Claude Code's own plugin CLI state (registry, marketplaces, cache). It is never symlinked from here. `user/shared/plugins/` in this repo holds declarations only. No source is vendored, and a plugin becomes active only when it is installed.
- **MCP secrets stay machine-local.** `user/shared/mcp/<name>/README.md` may contain registration commands but must use placeholders (`<your-api-key>`) for any secret values. The real `~/.claude.json` or `~/.claude/mcp.json` is out of scope. When a declaration needs a secret, add its name and location to `docs/SECRETS.md`.
