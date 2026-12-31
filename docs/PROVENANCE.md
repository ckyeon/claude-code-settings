# Provenance Tracking — Schema & Conventions

This repo records the upstream origin of every adopted skill / agent / command / hook / template via JSON sidecar files. The system is **opt-in**: only items adopted from external sources need provenance metadata. Items you wrote yourself are implicitly "original" (no sidecar).

## Why a sidecar (not inline frontmatter)?

`SKILL.md`, agent and command definitions, and `CLAUDE.md` get loaded into Claude Code's context when invoked. Embedding provenance metadata in those files would waste context tokens on every invocation. Sidecar files live next to the content but never get loaded into the agent context.

## Schema

A sidecar `.provenance.json` file contains a single object with a `provenance` array:

```json
{
  "provenance": [
    {
      "source": "https://github.com/zircote/.claude",
      "commit": "a1b2c3d4e5f67890abcdef1234567890abcdef12",
      "path": "skills/foo/",
      "license": "MIT",
      "adopted-as": "copied",
      "adopted-at": "2026-05-21",
      "notes": "Stripped npm-specific examples"
    }
  ]
}
```

### Fields

| Field | Type | Required | Description |
|---|---|---|---|
| `source` | string | yes | Full URL of the upstream repository (`https://` or `git@`) |
| `commit` | string | yes | Full 40-character SHA of the source commit. Tags are not used (they can move). |
| `path` | string | yes | Path within the source repo to the adopted content |
| `license` | string | yes | SPDX identifier (e.g., `MIT`, `Apache-2.0`, `GPL-3.0`). Use `Unknown` if upstream doesn't declare one; `None` for public-domain. |
| `adopted-as` | string | yes | `copied` (content reproduced) or `inspired-by` (own implementation, design borrowed) |
| `adopted-at` | string | yes | ISO 8601 date (`YYYY-MM-DD`) when this entry was recorded |
| `notes` | string | optional | Free-form notes (what was changed, why) |

### `copied` vs `inspired-by`

| Mode | When to use |
|---|---|
| `copied` | You took upstream content largely as-is, with at most minor edits. |
| `inspired-by` | You wrote your own implementation, but the design idea or structure came from the source. |

When in doubt, prefer `inspired-by` — lower bar for attribution.

## Sidecar placement

| Item shape | Sidecar location |
|---|---|
| Folder (e.g., `user/shared/skills/foo/`, `project-templates/nodejs/`) | `<folder>/.provenance.json` (dot-prefixed, inside the folder) |
| Single file (e.g., `user/shared/commands/x.md`, `user/shared/hooks/y.sh`) | `<file>.provenance.json` (sibling in the same directory) |

Rationale: dot-prefixed `.provenance.json` inside a folder is hidden by default in `ls`, keeping folder listings clean. File-sibling naming makes the association obvious at a glance.

## Multi-source items

When an item draws from multiple upstream sources (combining ideas from several repos), append another entry to the `provenance` array. `bin/adopt` does this automatically when invoked again against the same destination.

```json
{
  "provenance": [
    { "source": "https://github.com/foo/a", "commit": "...", "path": "...", "license": "MIT", "adopted-as": "inspired-by", "adopted-at": "2026-05-15" },
    { "source": "https://github.com/bar/b", "commit": "...", "path": "...", "license": "Apache-2.0", "adopted-as": "copied",      "adopted-at": "2026-05-21" }
  ]
}
```

## Pinning to something other than upstream HEAD

`bin/check-updates` compares each item's latest pin against upstream HEAD by default. Some items are deliberately pinned elsewhere, and against HEAD they would show as outdated forever. For those, add an optional top-level `track` key next to `provenance`:

```json
{
  "track": "release",
  "provenance": [ ... ]
}
```

| `track` | What `check-updates` compares the pin against | Example |
|---|---|---|
| absent | upstream HEAD | most items |
| `release` | the source's newest stable tag named `vX.Y.Z`. Pre-release suffixes, unprefixed `X.Y.Z`, and other tag names are ignored. | `user/shared/skills/herdr-core/` (ADR 0159) |
| `marketplace` | the `sha` the plugin's marketplace pins it to in `.claude-plugin/marketplace.json`. The marketplace is found through `enabledPlugins`, the same way `install.sh` finds it, so only `user/shared/plugins/<name>/` items can use this. | none now (ADR 0218) |

`track` sits at the top level rather than in a `provenance[]` entry, so a re-pin keeps it. `bin/re-pin` reads it: without `--commit` it moves the item to the same target `check-updates` compares against. `bin/adopt` run against an existing item still pins HEAD when `--commit` is omitted, and warns when that item sets `track`. When the target cannot be found (no stable tag, unknown marketplace, a marketplace entry without a `sha`, or an unknown `track` value), `check-updates` reports the item as `?` with the reason instead of falling back to HEAD. `bin/check-integrity` rejects any top-level key other than `provenance` and `track`, so a misspelled `track` key is caught instead of silently meaning HEAD.

## Using `bin/adopt`

```bash
bin/adopt --from <repo-url> \
          [--commit <sha-7-to-40>] \
          --path <path-in-source-repo> \
          --to <local-destination> \
          --mode copied|inspired-by \
          --license <SPDX> \
          [--notes "..."]
```

Without `--commit` it pins upstream HEAD. `bin/adopt --help` lists every option.

What it does:
1. Validates arguments
2. Clones the upstream blobless and resolves the short SHA to a full 40-character SHA
3. For `copied` mode: sparse-checks-out and copies `<path>` to `<to>`
4. For `inspired-by` mode: skips the copy (your local implementation must already exist at `<to>`)
5. Writes or appends to the sidecar JSON
6. Refreshes `SOURCES.md` with `bin/sources-index`, then runs `bin/check-integrity`
7. Prints a `git commit` command with trailers for you to run. With `--commit-now` it makes that commit itself, without an ADR or a `STATUS.md` update

What to do after it:
1. Review the diff and the new sidecar.
2. **Adopt what it delegates to.** An item whose delegates are missing does nothing. Resolve every integrity error before you commit. It usually means the item calls a skill that is not adopted yet.
3. Commit, together with `SOURCES.md`, the ADR, and the `STATUS.md` update. The trailers are for a commit whose only change is adopting one item. A commit that adopts several items, or adopts one as part of a larger change such as a new project template, names them in its message instead (ADR 0114). A re-pin commit carries no trailers either, because the sidecars already record each source and commit.

## Using `bin/sources-index`

```bash
bin/sources-index
```

Walks the repo for every `*.provenance.json` file and rewrites `SOURCES.md` with two views:
- **By path** — every adopted item with source, commit, mode, license, date
- **By source** — same items grouped by upstream repo

`bin/adopt` and `bin/re-pin` run it for you. Run it yourself after you move, delete, or hand-edit a sidecar.

## Declaring plugins

When a Claude Code plugin (with `.claude-plugin/plugin.json`) is installed via the official marketplace flow (`/plugin install <name>@<marketplace>`), the runtime artifact lives under `~/.claude/plugins/cache/<marketplace>/<name>/<version>/` and is managed by Claude Code's plugin CLI — not by this repo. To declare the plugin and record which upstream commit you last reviewed, keep a directory with no source in it:

1. Create `user/shared/plugins/<name>/` with a short `README.md` explaining that the directory is a declaration (no source vendored). The README satisfies `bin/adopt --mode inspired-by`'s "destination must exist" requirement.
2. Run `bin/adopt --mode inspired-by` against that directory with the upstream `--path plugins/<name>`.
3. Run `/plugin install <name>@<marketplace>` in a Claude Code session. It adds the plugin to `enabledPlugins` in `user/shared/settings.json`, so put that file in the same commit. A third-party marketplace needs `/plugin marketplace add <owner>/<repo>` first.

```bash
mkdir -p user/shared/plugins/<name>
$EDITOR user/shared/plugins/<name>/README.md   # see the canonical example below
bin/adopt --from <marketplace-repo-url> \
          --path plugins/<name> \
          --to user/shared/plugins/<name> \
          --mode inspired-by --license <SPDX>
```

This produces a sidecar with `adopted-as: "inspired-by"` and no source files. `bin/sources-index` lists the entry alongside `copied` ones; `install.sh` / `uninstall.sh` print the exact `/plugin marketplace add` + `/plugin install` (or `/plugin uninstall`) commands to run separately in a Claude Code session. For a plugin that only a project template enables, they print `claude plugin install` or `claude plugin uninstall` with `--scope project` instead, to run in a project's directory.

The sidecar deliberately does **not** record the marketplace — that lives in `settings.json` (`enabledPlugins` for the plugin's marketplace, `extraKnownMarketplaces` for a third-party marketplace's repo), and the install scripts read it from there. Duplicating it into the sidecar would let the two disagree, and it can't be derived from the sidecar's `source` URL: a marketplace is registered under the `name` in its own `marketplace.json`, which can differ from the repo's name.

`marketplace add` declares the marketplace in user settings by default, and user settings is `user/shared/settings.json`. A marketplace that only one project outside this repo uses belongs to that project: run `claude plugin marketplace add <owner>/<repo> --scope project` from the project's directory. To move a declaration that already landed here, add it at project scope first, then run `claude plugin marketplace remove <name> --scope user`. Keep the `--scope`: without it, `remove` drops the declaration from every scope, and removing the last declaration of a marketplace uninstalls every plugin installed from it (ADR 0095).

Canonical example in this repo:
- `user/shared/plugins/clangd-lsp/` — plugin that only the `cpp` template enables, so its README installs it at project scope

When to prefer this over **split adoption** (copying skills/commands out of a plugin): declare the plugin whenever it ships through a marketplace you've already added, or when the plugin has a `.claude-plugin/plugin.json` and you want Claude Code's official loader to handle activation. Use split adoption when you want only one artifact from a plugin and don't want the rest, or when the upstream isn't a marketplace plugin at all.

## Declaring MCP servers

Not every server is declared here. `user/shared/mcp/README.md` § "Where a server goes" has the rule. Declared Model Context Protocol (MCP) servers are registered per-machine via `claude mcp add ...`, and the registration — including any API-key headers — lives in machine-local `~/.claude.json` (or `~/.claude/mcp.json` on some setups). That file holds secrets and is **never** committed here. To declare which servers belong to the user-scope setup, mirror how plugins are declared:

1. Create `user/shared/mcp/<name>/` with a `README.md` describing what the server provides and the exact `claude mcp add ...` registration command. Use placeholders (`<your-api-key>`) for any secret values — never paste real credentials.
2. If the server has a public upstream repo (the server source, not the hosted backend), pin a commit via `bin/adopt --mode inspired-by`:

```bash
mkdir -p user/shared/mcp/<name>
$EDITOR user/shared/mcp/<name>/README.md   # see canonical example below
bin/adopt --from <upstream-repo-url> \
          [--commit <sha>] \
          --path <path-in-repo> \
          --to user/shared/mcp/<name> \
          --mode inspired-by --license <SPDX>
```

Use `.` for `<path-in-repo>` when the whole repo is the server. For servers with no public source (hosted-only HTTP MCPs without a published repo), skip step 2 — the README alone is enough. `lib/declarations.py` counts every directory under `user/shared/mcp/` as a declaration, so sidecar presence is optional. `bin/check-integrity` rejects a declaration whose README is missing.

`install.sh` / `uninstall.sh` print MCP-name hints reminding you to run `claude mcp add` (or `claude mcp remove`) on each machine.

Canonical example:
- `user/shared/mcp/context7/` — hosted HTTP MCP server with an API-key header. README captures the registration command with `<your-api-key>` placeholder; the real key lives only in machine-local config.

## License compatibility

Each provenance entry records the upstream `license`. The auto-generated `SOURCES.md` provides a single browseable attribution list, which usually satisfies MIT / Apache-2.0 / BSD attribution requirements. For GPL-licensed sources, redistribution constraints apply — `SOURCES.md` is a starting point, not a substitute for license review.

## Edge cases

| Situation | What to do |
|---|---|
| Rename or move an adopted item | Move the sidecar along with it. Run `bin/sources-index` to refresh. |
| Delete an adopted item | Delete the sidecar too. Run `bin/sources-index`; the entry disappears from `SOURCES.md`. |
| Upstream has new commits since adoption | Run `bin/re-pin <item>`. A new entry is appended and the older entry stays as history. |
| Adopted from a private repo | Same flow. The full SHA is recorded; viewers without access to the private repo can still see the metadata. |
| Tags only, no commit SHA available | Pick the commit the tag pointed to at the time. Tags can move; record the SHA, not the tag. |
| A new upstream skill or plugin whose adoption is put off | Add it to `docs/deferred-upstream.json` as `{"source": <repo url>, "path": <upstream path>, "adr": "<NNNN>", "note": <optional>}` under `"deferred"`, in the commit of the ADR that puts it off. `bin/check-updates` lists every entry on each run, because the structure scan stops reporting the entry once the source's pins move past the commit that added it. Remove the entry when it is adopted or skipped (ADR 0169). |
| Adopted content rewritten far enough that upstream no longer describes it | Append an entry with `"source": "self"` and `"adopted-as": "inspired-by"`, and use `notes` to say what changed and why. `commit` / `path` / `license` are omitted — there is nothing upstream left to pin. Written by hand; `bin/adopt` does not produce these. Example: `user/shared/CLAUDE.md.provenance.json`. |
| A `copied` item that keeps a deliberate local edit | Keep `copied` while the edit stays one small block. Append an entry by hand with the same `commit`, the day of the edit as `adopted-at`, and `notes` naming the edit and its ADR. Move the item only with `bin/re-pin`, which stops on any local difference. `bin/adopt` copies over it without checking. When `bin/re-pin` reports the difference, re-pin the item alone with `--overwrite-local` and `--notes`, then re-insert the block from the file before the overwrite (`git show HEAD:<path>`). Example: `user/shared/skills/to-tickets/` (ADR 0100). |

## Files in this system

| Path | Role |
|---|---|
| `bin/adopt` | Adoption helper — record sources |
| `bin/re-pin` | Move the pin of items already recorded |
| `bin/sources-index` | Regenerate `SOURCES.md` |
| `bin/check-integrity` | Static validation. Checks skill frontmatter and cross-references, relative links, sidecars, plugin and MCP declarations, the lists of template kinds, ADR prose, and the copies `claude-ai/copies.json` declares |
| `lib/sidecars.py` | Reads, appends to, and validates sidecars. Every tool goes through it |
| `lib/gitclone.py` | Clones an upstream, trying again after a failure. Every tool that clones goes through it |
| `SOURCES.md` | Auto-generated index, committed alongside content |
| `docs/deferred-upstream.json` | Upstream entries whose adoption was put off, listed by `bin/check-updates` |
| `docs/PROVENANCE.md` | This document |

## Dependencies

- `python3` (standard library only — no `pip install` needed)
- `git` (any modern version with `sparse-checkout` and `--filter=blob:none`)
- `bash` 3.2+ (macOS-default-compatible)
