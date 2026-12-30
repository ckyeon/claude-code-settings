# claude-code-settings — Agent operations

This repo manages Claude Code settings across User and Project scopes, with provenance tracking for items adopted from external repos. Most changes happen through Claude Code or agent sessions. The conventions below codify what's converged on so far. Read these before making changes.

## Repo at a glance

- `user/{shared,mac,linux}/`. User-scope settings, symlinked into `~/.claude/` by `./install.sh`.
- `user/shared/plugins/`. Declared plugins, installed via Claude Code's `/plugin install`. Not symlinked. See `docs/PROVENANCE.md` § "Declaring plugins".
- `user/shared/mcp/`. Declared MCP servers, registered via `claude mcp add`. Not symlinked. See `docs/PROVENANCE.md` § "Declaring MCP servers". Secrets (API keys) stay in machine-local `~/.claude.json` and never enter this repo.
- `claude-ai/skills/`. Declared claude.ai skills, uploaded by hand and synced back into Claude Code. Not symlinked. See `claude-ai/README.md`. `korean-review` holds a copy of `user/shared/rules/korean-writing.md` in its `SKILL.md`. A change to that rule means making the same change in the copy and uploading `korean-review` again. Uploading is the only step that is the user's: build the zip yourself, send it to the user, and run `bin/check-machine` once they say it is uploaded. `claude-ai/instructions.md` holds the personal instructions the user pastes into claude.ai. After changing it, ask the user to paste it again.
- `cloud/`. Puts the global instructions into cloud sessions. `environment-setup.sh` is pasted into a cloud environment by hand, and `install.sh` there copies the files it lists from `user/shared/`. After changing `environment-setup.sh`, ask the user to paste it again. See `cloud/README.md` (ADR 0196).
- `.claude/skills/`. Project-scope skills (e.g., `check-updates`). Only active when working in this repo.
- `.claude/settings.json`, `.claude/hooks/`. Project-scope config. A `Stop` hook runs `bin/check-integrity` when a session here ends and asks Claude to fix any errors before stopping. A `SessionStart` hook reports how many suggestions wait in `inbox/`. Only active in this repo.
- `project-templates/`. Templates copied into a project once by `bin/apply-template`. In a session, the user-scope skill `apply-project-template` runs it, and a `SessionStart` hook (`user/shared/hooks/suggest-project-template.py`) tells Claude when a directory looks like a new project (ADR 0097).
- `.eval-work/`. Skill drafts and eval workspaces, kept here because the session scratchpad gets cleaned and a draft under `user/shared/skills` would already be live. Gitignored and machine-local. Create it with `mkdir .eval-work`. Nothing in it is needed to reproduce a machine (ADR 0175).
- `STATUS.md`. What works now, what is left to do, and recent work, in the form `user/shared/rules/status-file.md` sets (ADR 0191).
- `inbox/`. Suggestions that sessions in other projects leave for this repo through the user-scope skill `suggest-setting` and `bin/suggest-setting`. Gitignored and machine-local. See § "Process suggestions" (ADR 0098).
- `bin/adopt`, `bin/re-pin`, `bin/sources-index`, `bin/check-updates`. Provenance tooling. JSON sidecars plus an auto-generated `SOURCES.md`. `bin/adopt` records an item for the first time, and `bin/re-pin` moves the pin of one already recorded.
- `bin/check-integrity`. Static validation. Catches items whose dependencies were never adopted. Complements `check-updates` (freshness) with a function check.
- `bin/check-machine`. Compares this machine with what the repo owns and declares. It reads machine state, so its result differs per machine and it stays out of the `Stop` hook.
- `evals/`. Runs fixed tasks with and without parts of the user-scope settings, to judge whether each part still changes behavior on a given model. Run it when a new model ships. It spends the subscription's usage limit, so it never runs from a hook. See `evals/README.md`. Its `probe` command runs one session in a given directory, the way to check what a project template's settings allow.
- `docs/PROVENANCE.md`. Schema and edge cases for provenance.
- `docs/adr/`. Architecture Decision Records for this repo's own operational decisions.
- `docs/research/`. Research done to decide whether to change a setting, with a source for each claim. The ADR that makes the decision points to its file (ADR 0171).

## Scope

The goal is reproduction: a new machine or a cloud session reaches the same Claude Code environment from this repo and its docs alone. Classify anything new by this rule:

1. A setting file a person writes, holding no secret, is **owned**: it lives here and `install.sh` symlinks it.
2. Anything a command creates on the machine is **declared**: record the item together with the command that creates it.
3. State that Claude Code or the account writes, and every secret value, is **out of scope**.

`docs/scope.md` lists every item's level. Update it when an item's level changes. `GLOSSARY.md` defines the terms. This repo covers Claude Code, on a machine and in cloud sessions, plus the claude.ai skills under `claude-ai/skills/`, which sync into Claude Code, and the claude.ai personal instructions in `claude-ai/instructions.md`.

## Workflows

### Adopt an external item

1. `bin/adopt --from <url> [--commit <sha>] --path <p> --to <dest> --mode copied|inspired-by --license <SPDX> [--notes "..."]`. Omitting `--commit` pins to upstream HEAD. Auto-runs `bin/sources-index` unless `--no-index`, then `bin/check-integrity` unless `--no-check`.
2. Review the diff and the new `.provenance.json` sidecar. **If the integrity check warned, resolve it before committing.** Usually it means the item delegates to a skill you haven't adopted yet.
3. Commit using the printed `git commit ... --trailer ...` form (include `SOURCES.md`), or pass `--commit-now` to step 1 to skip the copy-paste. The trailers are for a commit whose only change is adopting one item, the commit `--commit-now` makes. A commit that adopts several items, or adopts one as part of a larger change such as a new project template, names them in its message instead.
4. Push only on explicit user request.

### Declare a plugin

Claude Code marketplace plugins (installed via `/plugin install <name>@<marketplace>`) are activated by the plugin CLI, not by this repo's symlinks. To declare one and record its provenance:

1. `mkdir -p user/shared/plugins/<name> && $EDITOR user/shared/plugins/<name>/README.md`
2. `bin/adopt --from <marketplace-repo-url> --path plugins/<name> --to user/shared/plugins/<name> --mode inspired-by --license <SPDX>`

`/plugin install` updates `user/shared/settings.json`. Include that file in the same commit. Those entries are load-bearing beyond activation: `install.sh` and `uninstall.sh` resolve each plugin's marketplace from `enabledPlugins` and each third-party marketplace's repo from `extraKnownMarketplaces` to print exact commands. A plugin declared under `user/shared/plugins/` but missing from every `enabledPlugins` (user scope, or a project template's) prints as a warning instead of a usable command.

Third-party marketplaces must be registered per-machine with `/plugin marketplace add <owner>/<repo>` before `/plugin install`. `extraKnownMarketplaces` does not do it for you. Note the argument is the repo, not the marketplace name (`openai/codex-plugin-cc`, not `openai-codex`).

`marketplace add` declares the marketplace in user settings by default, and user settings is `user/shared/settings.json`. A marketplace that only one project outside this repo uses belongs to that project: run `claude plugin marketplace add <owner>/<repo> --scope project` from the project's directory. To move a declaration that already landed here, add it at project scope first, then run `claude plugin marketplace remove <name> --scope user`. Removing the last declaration of a marketplace uninstalls every plugin installed from it (ADR 0095).

`install.sh` and `uninstall.sh` print `/plugin install` reminders listing declared plugins. Canonical examples: `user/shared/plugins/hookify/`, `user/shared/plugins/claude-md-management/`, `user/shared/plugins/commit-commands/`, `user/shared/plugins/skill-creator/`.

### Declare an MCP server

Declare stdio servers and servers that take a secret in a header. A server that signs in with OAuth stays a claude.ai connector and is not declared here, unless a connector can't do the job. `user/shared/mcp/README.md` § "Where a server goes" has the rule (ADR 0125).

MCP servers are registered per-machine via `claude mcp add` and their config (including API-key headers) lives in machine-local `~/.claude.json`. Secrets are never committed here. To declare which servers belong to the user-scope setup:

1. `mkdir -p user/shared/mcp/<name> && $EDITOR user/shared/mcp/<name>/README.md`. The README must include the exact `claude mcp add ...` command with placeholder values for any secrets (e.g., `<your-api-key>`).
   - **Gotcha:** `--header` and `-e` are variadic. Place them **after** `<name>` and `<commandOrUrl>` (or cap with `--`), or they'll greedily consume the positionals and emit `missing required argument 'name'`. Header values use HTTP-style `"Key: value"`, not `"Key=value"`.
2. (Optional, only if a public upstream repo exists) `bin/adopt --from <repo-url> --path <path> --to user/shared/mcp/<name> --mode inspired-by --license <SPDX>`. Use `.` for `<path>` if the entire repo is the server (as with `context7`).

`install.sh` and `uninstall.sh` print `claude mcp add` and `claude mcp remove` reminders listing declared servers. Canonical example: `user/shared/mcp/context7/`.

### Add a self-authored item

Just create the file or folder under `user/shared/{skills,commands,agents,hooks,rules,output-styles}/`. No sidecar. In an opt-in scheme, "no provenance metadata" means "original work".

A kind of path `install.sh` does not link yet also goes into `list_owned_links` in `lib/common.sh`. `install.sh`, `uninstall.sh`, and `bin/check-machine` all read that list.

### Check for upstream updates

Run `bin/check-updates` or use the `/check-updates` skill in a Claude Code session. The script compares pinned commits against upstream HEAD, or against the newest stable release or the marketplace's pinned sha when a sidecar sets a top-level `track` (see `docs/PROVENANCE.md`). In `--deep` mode it also reports the skills and plugins each source repo added or removed since the pin (ADR 0037, ADR 0070). An entry whose adoption is put off goes into `docs/deferred-upstream.json`, which every run lists, because the scan stops reporting it once the pins move past it (ADR 0169). The skill layers judgment on top: whether tracked paths actually changed, and what the structural changes mean.

### Check that adopted items still work

Run `bin/check-integrity` (add `--strict` to fail on warnings too). It is static, offline, and deterministic, with no LLM, no network, and no side effects, so it is safe to run on every change.

`check-updates` answers "is this pinned to the latest upstream?". `check-integrity` answers "does this still function?". An item can be perfectly fresh and completely broken: `grill-with-docs` was re-synced four times while both skills it delegates to were absent (ADR 0020).

Six failure classes it catches:

- **Skill cross-references** — a `` `/name` ``, a bold `**name**`, or a backticked `` `name` `` written next to the noun "skill", or a quoted or backticked name near the phrase "Skill tool" (`call the Skill tool with "name"`), must resolve to an installed skill (this repo's `user/shared/skills/`, or one vendored in an installed plugin). Errors are high-precision. A second, softer pass warns on other unresolved `` `/token` `` refs. Template skills under `project-templates/*/.claude/skills/` get the cross-reference check only, and may also resolve to skills in the same template.
- **Provenance sidecars** — valid JSON, non-empty `provenance[]`, required fields present, no top-level keys other than `provenance` and `track`, and a valid `track` value. `"source": "self"` entries are exempt from `commit`, `path`, and `license` (see `docs/PROVENANCE.md` § "Edge cases").
- **Declarations** — every `user/shared/mcp/<name>/` README holds its `claude mcp add` command, and every `user/shared/plugins/<name>/` README its `plugin install` command. It warns when a declared plugin is enabled in no `settings.json`, or a plugin enabled at user scope has no declaration.
- **Template kinds** — the kinds listed in the `apply-project-template` skill (description and table) and in `README.md` (the `apply-template` comment) match the directories under `project-templates/`. Adding a template means adding it to all three.
- **ADR prose** — from ADR 0116 on, an ADR's prose holds no arrow (`→`, `->`, `=>` and the like) and no semicolon. `user/shared/rules/korean-writing.md` asks for the relation in words. Tables, code, block quotes, and quoted text are exempt.
- **Declared copies** — `claude-ai/copies.json` names each section that copies a file and where the copy differs, as trimmed or reworded text. With those differences applied, the source must equal the copy. `korean-review` holds the Korean rule this way (ADR 0149).

**When adopting an item, adopt what it delegates to.** Upstream categories don't always match: `grilling` lives under `skills/productivity/` while the skills that call it are in `skills/engineering/`, which is all the original adoption walked. `bin/adopt` now runs this check itself and warns before you commit (suppress with `--no-check`). The check sees only references worded as one, so `bin/adopt` and `bin/re-pin` also warn when a copied item names, in backticks alone, an upstream skill or plugin that is not installed here (ADR 0170). The rule is enforced by the tool, not by remembering it.

A warning mid-chain is expected: adopting the first of three dependencies leaves the other two unresolved. Finish the chain, then confirm `bin/check-integrity` is clean.

**Changes that never touch `bin/adopt`**, such as a hand-written skill, an edited `SKILL.md`, or a deleted skill that others still reference, are covered by the project-scope `Stop` hook in `.claude/settings.json`. It runs the same check when a session here ends and blocks once, feeding the errors back so they get fixed while the session is still open. It stays silent when clean, and downgrades to a plain message if `stop_hook_active` is already set, so it cannot loop.

### Check a machine

Run `bin/check-machine` after setting up a machine, and after adding or removing a plugin or MCP server declaration or uploading a claude.ai skill. A run with no errors is the definition of a reproduced machine. `bin/check-machine --help` lists what is an error and what only warns. It reads only names from `~/.claude.json` and never looks at secrets.

### Record a decision

This section applies here in place of `user/shared/rules/adr.md` (ADR 0213). Record an ADR in `docs/adr/` for **every** change to this repo. The user wants a complete history of decision records, not a selective log. When in doubt, write one. Never delete an ADR, even one the code no longer follows and even where the `domain-modeling` skill says to. When a decision changes, write a new ADR and name in it the number of the ADR it replaces (ADR 0166). The one exception is a commit that changes only `STATUS.md`, which gets no ADR (ADR 0191). Scale the depth to the decision: a trivial change gets a one-line ADR, a consequential one gets the optional sections below.

Steps:

1. Pick the next sequential number: `docs/adr/NNNN-slug.md`.
2. Write a short title and a 1-3 sentence summary (what was decided and why). Add the optional sections Status, Considered Options, and Consequences only when they add genuine value.
3. Commit with the change it documents.

### Re-pin an item to a newer upstream commit

Run `bin/re-pin <item>...` with the local paths of the items to move. Each goes to its comparison target: upstream HEAD, or the newest release or marketplace pin when its sidecar sets `track`. Pass `--commit <sha>` to pin somewhere else. The sidecar gets a new entry and the older one stays as history.

A `copied` item's files are replaced. If its local copy differs from upstream at the old pin, that item is left alone and the difference is listed. Decide whether the local edit should survive before passing `--overwrite-local`. An item that keeps a deliberate edit says so in its sidecar `notes`, and `docs/PROVENANCE.md` § "Edge cases" gives the steps.

`bin/re-pin` clones each source once and reports upstream structure changes once per source, the same check `check-updates --deep` runs (ADR 0039, ADR 0070, ADR 0085). A re-pin commit carries no trailers: the sidecars already record each source and commit.

### Process suggestions

Process the files in `inbox/` when the user asks:

1. Read the suggestions oldest first, and check each against the current files. The setting may have changed since the suggestion was written. A suggestion with an `이어서:` line continues the file it names, so handle the two together.
2. Recommend one outcome per suggestion, with the reason: take it as written, take it changed, hold it, or drop it. The user decides.
3. Carry out a taken suggestion through the usual workflow, ADR and commit included. This repo is public, so the ADR, the commit message, and the change itself state the setting's problem in its own terms and keep the other project's names, paths, and code out.
4. Delete each suggestion file once its change is committed or the user drops it. Before deleting one, run `bin/suggest-setting --list` and look for an `이어서:` line that names it. Such a suggestion may have arrived after step 1, and it is handled together with the file it continues. A held suggestion stays in `inbox/`: write what was decided, any draft, and the open questions under a `처리 경과` section in its file, so the next pass starts from there.

## Guardrails

- **Commit per ADR.** When the work one ADR covers is finished and `bin/check-integrity` is clean, commit it without asking. Stage only that work's files. Then update `STATUS.md` with that commit's hash and commit it by itself, also without asking.
- **`/teach` runs outside this repo.** Its learning records would mix with the settings and need an ADR for every change. The skill uses the directory it runs in, so ask the user to start it in a directory elsewhere.
- **`./install.sh` needs explicit confirmation.** It backs up existing `~/.claude/` content (including `skills/`, which the user has many of) before symlinking. Always explain the impact and confirm before running.
- **No `git config` changes** through tooling, including `--set-upstream`. The user manages remote configuration themselves.
- **No `git push` without an explicit request.**
- **Run `tests/run.sh` after changing anything under `bin/`, `lib/`, `cloud/`, or `user/shared/hooks/`.** It exercises the tools against a fake upstream in a temp dir and touches nothing real. Add a check there for each behavior you add or fix.
- **Dependencies stay minimal**: Python 3 stdlib + bash 3.2 only. Don't introduce `yq`, `PyYAML`, `jq`, or other external deps.
- **Provenance lives in sidecars only.** Never inline in `SKILL.md`, agent, command, or `CLAUDE.md` frontmatter. Those files load into Claude's context when invoked, so embedded metadata becomes context noise.
- **Two `plugins/` directories. Don't confuse them.** `~/.claude/plugins/` is Claude Code's own plugin CLI state (registry, marketplaces, cache). It is never symlinked from here. `user/shared/plugins/` in this repo holds declarations only. No source is vendored, and activation is via `/plugin install`.
- **MCP secrets stay machine-local.** `user/shared/mcp/<name>/README.md` may contain registration commands but must use placeholders (`<your-api-key>`) for any secret values. The real `~/.claude.json` or `~/.claude/mcp.json` is out of scope. When a declaration needs a secret, add its name and location to `docs/SECRETS.md`.

## References

- [`README.md`](README.md): what a person reads first. Setup, changing a setting, using a template. Details go in `docs/` (ADR 0210)
- [`docs/scope.md`](docs/scope.md): every item's level
- [`docs/machine-setup.md`](docs/machine-setup.md): per-machine setup that `install.sh`, `/plugin install`, and `claude mcp add` do not cover
- [`docs/PROVENANCE.md`](docs/PROVENANCE.md): provenance schema, conventions, edge cases
- [`docs/adr/`](docs/adr/): decision records
- `bin/adopt --help`: adoption CLI reference
