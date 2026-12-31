#!/usr/bin/env bash
# Tests for the tools under bin/, the modules under lib/, and the hooks under
# user/shared/hooks/.
#
# Two layers. The modules in lib/*.py and the hooks are tested at their own
# interface by tests/test_*.py (unittest). The tools are tested end to end here: a throwaway
# copy of the tooling plus a fake upstream in a temp dir, run with HOME pointed
# at an empty directory. Nothing touches the real repo, ~/.claude, or the network.
#
# Usage: tests/run.sh
# Exit: 0 when every check passes, 1 otherwise.

set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/settings-tests.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/home" "$TMP/tmp"

PASS=0
FAIL=0

ok() { PASS=$((PASS + 1)); printf '  ok    %s\n' "$1"; }
bad() {
  FAIL=$((FAIL + 1))
  printf '  FAIL  %s\n' "$1"
  if [ -n "${2:-}" ]; then printf '%s\n' "$2" | head -25 | sed 's/^/          /'; fi
}
# has <description> <output> <needle>
has() { case "$2" in *"$3"*) ok "$1" ;; *) bad "$1" "missing: $3"$'\n'"--- output ---"$'\n'"$2" ;; esac; }
lacks() { case "$2" in *"$3"*) bad "$1" "unexpected: $3"$'\n'"--- output ---"$'\n'"$2" ;; *) ok "$1" ;; esac; }
# eq <description> <actual> <expected>
eq() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1" "expected: $3"$'\n'"actual:   $2"; fi; }

# Every git and tool call runs without the user's global config or plugin cache.
git_clean() { HOME="$TMP/home" GIT_CONFIG_NOSYSTEM=1 git -c user.name=test -c user.email=test@example.invalid "$@"; }
# run <command...> — inside the sandbox repo, output and stderr together.
run() { (cd "$REPO" && HOME="$TMP/home" GIT_CONFIG_NOSYSTEM=1 TMPDIR="$TMP/tmp" "$@") 2>&1; }

# ----- Module tests ----------------------------------------------------------
echo "lib modules (unittest)"
if out="$(PYTHONDONTWRITEBYTECODE=1 python3 -W error -m unittest discover -s "$ROOT/tests" -p 'test_*.py' 2>&1)"; then
  ok "$(printf '%s\n' "$out" | grep '^Ran ')"
else
  bad "module tests" "$out"
fi

# ----- Fake upstream ---------------------------------------------------------
# tests/upstream.py builds it, the same repository the module tests use: c1 is
# what items are first adopted from, c2 changes content and structure, and c3
# changes nothing structural.
UP="$TMP/upstream"
eval "$(python3 "$ROOT/tests/upstream.py" "$UP")"
SRC="file://$UP"

# ----- Sandbox repo ----------------------------------------------------------
REPO="$TMP/repo"
mkdir -p "$REPO/user/shared/skills" "$REPO/user/shared/hooks"
cp -R "$ROOT/bin" "$ROOT/lib" "$REPO/"
# bin/check-integrity judges ADR prose with this hook's findings() (ADR 0139).
cp "$ROOT/user/shared/hooks/flag-prose-symbols.py" "$REPO/user/shared/hooks/"
git_clean -C "$REPO" init -q -b main

adopt() { # adopt <commit> <upstream-path> <dest> [mode]
  run bin/adopt --from "$SRC" --commit "$1" --path "$2" --to "$3" \
    --mode "${4:-copied}" --license MIT --no-index --no-check
}
sidecar_entries() { python3 -c 'import json,sys; print(len(json.load(open(sys.argv[1]))["provenance"]))' "$1"; }

# ----- bin/adopt -------------------------------------------------------------
echo "bin/adopt"

out="$(adopt "$C1" skills/eng/a user/shared/skills/a)"
eq "first adoption copies the skill" "$(sed -n 5p "$REPO/user/shared/skills/a/SKILL.md")" "a v1"
eq "first adoption writes one sidecar entry" "$(sidecar_entries "$REPO/user/shared/skills/a/.provenance.json")" "1"
lacks "first adoption prints no structure warning" "$out" "Upstream structure changed"
adopt "$C1" skills/eng/r user/shared/skills/r >/dev/null
adopt "$C1" skills/eng/z user/shared/skills/z >/dev/null
# p lives in another tracked dir and is already at the newest commit, so the
# source's items sit at two different pins.
adopt "$C3" skills/prod/p user/shared/skills/p >/dev/null

# check-updates needs the pre-re-pin state, so it runs before the re-pin below.
echo "bin/check-updates"

out="$(run bin/check-updates)"; rc=$?
eq "fast check exits 1 when pins are behind" "$rc" "1"
has "fast check counts the outdated source" "$out" "1 outdated"

out="$(run bin/check-updates --deep)"
has "deep marks a content change as CHANGED" "$out" "CHANGED    1 commit  user/shared/skills/a"
has "deep marks an untouched path as pin-only" "$out" "pin-only     user/shared/skills/z"
has "deep reports a new sibling" "$out" "NEW      upstream added   skills/eng/c"
has "deep flags a removed entry that is adopted here" "$out" "skills/eng/r  ** adopted here **"
has "deep reports a new skill outside the tracked dirs" "$out" "skills/beta/new  (outside tracked dirs)"
deep_json="$(ls -d "$TMP"/tmp/check-updates-deep-*/deep.json 2>/dev/null | head -1)"
scopes="$(python3 -c 'import json,sys; print(",".join(sorted(r["scope"] for r in json.load(open(sys.argv[1]))["structure"])))' "$deep_json" 2>&1)"
eq "deep.json labels each structure record with its scope" "$scopes" "elsewhere,sibling"
fields="$(python3 -c 'import json,sys; r=json.load(open(sys.argv[1]))["items"][0]; print("target" in r, "head" in r)' "$deep_json" 2>&1)"
eq "deep.json names the comparison target once" "$fields" "True False"

echo "bin/adopt (re-pin)"

out="$(adopt "$C2" skills/eng/a user/shared/skills/a)"
eq "re-pin updates the content" "$(sed -n 5p "$REPO/user/shared/skills/a/SKILL.md")" "a v2"
eq "re-pin appends a sidecar entry" "$(sidecar_entries "$REPO/user/shared/skills/a/.provenance.json")" "2"
has "re-pin warns about a new sibling" "$out" "NEW      skills/eng/c"
has "re-pin flags a removed sibling that is adopted here" "$out" "REMOVED  skills/eng/r  ** adopted here **"
has "re-pin warns about a new skill outside the tracked dirs" "$out" "skills/beta/new  (outside tracked dirs)"

out="$(adopt "$C3" skills/eng/a user/shared/skills/a)"
lacks "re-pin with no structure change prints no warning" "$out" "Upstream structure changed"

mkdir -p "$REPO/user/shared/plugins/gone"
printf 'declared\n' > "$REPO/user/shared/plugins/gone/README.md"
adopt "$C1" skills/eng/r user/shared/plugins/gone inspired-by >/dev/null
out="$(adopt "$C3" skills/eng/r user/shared/plugins/gone inspired-by)"
has "inspired-by re-pin warns when the path vanished upstream" "$out" "does not exist upstream"
rm -rf "$REPO/user/shared/plugins"

echo "bin/adopt --commit-now"

# A repo of its own, because the sandbox repo has no commits.
NOW="$TMP/commit-now"
mkdir -p "$NOW"
cp -R "$ROOT/bin" "$ROOT/lib" "$NOW/"
git_clean -C "$NOW" init -q -b main
git_clean -C "$NOW" add -A
git_clean -C "$NOW" commit -q -m base
adopt_now() { # adopt_now <dest> <mode>
  (cd "$NOW" && HOME="$TMP/home" GIT_CONFIG_NOSYSTEM=1 TMPDIR="$TMP/tmp" \
    GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid \
    GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid \
    bin/adopt --from "$SRC" --commit "$C1" --path skills/eng/a --to "$1" \
    --mode "$2" --license MIT --no-check --commit-now) 2>&1
}
now_status() { git_clean -C "$NOW" status --porcelain --untracked-files=all; }

printf 'x\n' > "$NOW/stray"
out="$(adopt_now user/shared/skills/a copied)"; rc=$?
eq "an unrelated change is refused" "$rc" "1"
has "the unrelated file is named" "$out" "  stray"
eq "a refusal writes nothing" "$(now_status)" "?? stray"
rm "$NOW/stray"
out="$(adopt_now user/shared/skills/a copied)"; rc=$?
eq "running again commits, in a folder that is all new" "$rc" "0"
eq "the retry leaves one sidecar entry" "$(sidecar_entries "$NOW/user/shared/skills/a/.provenance.json" 2>&1)" "1"
has "the commit carries the trailers" "$(git_clean -C "$NOW" log -1 --format=%B)" "Source-Commit: $C1"
eq "the commit leaves the tree clean" "$(now_status)" ""

mkdir -p "$NOW/docs"
printf 'mine\n' > "$NOW/docs/한글 이름.md"
out="$(adopt_now "docs/한글 이름.md" inspired-by)"; rc=$?
eq "a file name git would quote is not unrelated" "$rc" "0"
eq "its sidecar is committed too" "$(now_status)" ""
git_clean -C "$NOW" mv "docs/한글 이름.md" docs/moved.md
out="$(adopt_now docs/moved.md inspired-by)"; rc=$?
eq "a rename from outside the item is refused" "$rc" "1"
has "the old name is listed" "$out" "  docs/한글 이름.md"

echo "bin/check-updates (after re-pin)"

adopt "$C3" skills/eng/z user/shared/skills/z >/dev/null
rm -rf "$REPO/user/shared/skills/r"
out="$(run bin/check-updates)"; rc=$?
eq "fast check exits 0 when every pin matches" "$rc" "0"
lacks "an absent deferred list prints nothing" "$out" "Deferred upstream entries"

mkdir -p "$REPO/docs"
printf '{"deferred":[{"source":"%s","path":"skills/eng/c","adr":"0001"},{"source":"%s","path":"skills/eng/a","adr":"0002"}]}\n' "$SRC" "$SRC" > "$REPO/docs/deferred-upstream.json"
out="$(run bin/check-updates)"; rc=$?
eq "deferred entries leave the exit code alone" "$rc" "0"
has "a deferred entry is listed with its ADR" "$out" "skills/eng/c  (ADR 0001)"
has "a deferred entry already adopted says so" "$out" "adopted at user/shared/skills/a"
printf '{"deferred":{}}\n' > "$REPO/docs/deferred-upstream.json"
out="$(run bin/check-updates 2>&1)"; rc=$?
eq "a malformed deferred list exits 2" "$rc" "2"
rm -rf "$REPO/docs"

mkdir -p "$REPO/misc/unreachable"
printf '{"provenance":[{"source":"file://%s/nowhere","commit":"%s","path":"x","license":"MIT","adopted-as":"inspired-by","adopted-at":"2026-01-01"}]}\n' "$TMP" "$C1" > "$REPO/misc/unreachable/.provenance.json"
out="$(run bin/check-updates)"; rc=$?
eq "fast check exits 2 when a source cannot be reached" "$rc" "2"
has "the unreachable source is counted" "$out" "1 unreachable"
rm -rf "$REPO/misc"

# ----- bin/re-pin ------------------------------------------------------------
echo "bin/re-pin"

adopt "$C1" skills/eng/b user/shared/skills/b >/dev/null
out="$(run bin/re-pin user/shared/skills/b user/shared/skills/z)"; rc=$?
eq "re-pin exits 0 when items move or are already current" "$rc" "0"
has "re-pin reports the item it moved" "$out" "moved    user/shared/skills/b"
has "re-pin reports an item already at its target" "$out" "current  user/shared/skills/z"
eq "re-pin appends a sidecar entry without being told the source" "$(sidecar_entries "$REPO/user/shared/skills/b/.provenance.json")" "2"
has "re-pin ends with one integrity check" "$out" "Integrity check: clean."

adopt "$C1" skills/eng/a user/shared/skills/twice >/dev/null
out="$(run bin/re-pin user/shared/skills/twice ./user/shared/skills/twice/)"
has "an item named twice, in two spellings, counts once" "$out" "1 moved, 0 already current"
eq "it gets one new sidecar entry" "$(sidecar_entries "$REPO/user/shared/skills/twice/.provenance.json")" "2"
rm -rf "$REPO/user/shared/skills/twice"

adopt "$C2" skills/eng/c user/shared/skills/c >/dev/null
printf 'edited here\n' >> "$REPO/user/shared/skills/c/SKILL.md"
out="$(run bin/re-pin user/shared/skills/c)"; rc=$?
eq "re-pin exits 1 when an item was edited locally" "$rc" "1"
has "re-pin names what differs" "$out" "changed locally: SKILL.md"
out="$(run bin/re-pin --overwrite-local user/shared/skills/c)"; rc=$?
eq "--overwrite-local replaces the edited copy" "$rc" "0"

adopt "$C1" notes.md user/shared/notes.md >/dev/null
eq "adopt copies a single file" "$(cat "$REPO/user/shared/notes.md")" "a single file"
if [ -f "$REPO/user/shared/notes.md.provenance.json" ]; then ok "a file item keeps its sidecar beside it"; else bad "a file item keeps its sidecar beside it"; fi
run bin/re-pin user/shared/notes.md >/dev/null
eq "re-pin moves a single-file item" "$(cat "$REPO/user/shared/notes.md")" "a single file, edited"

out="$(run bin/re-pin)"; rc=$?
eq "re-pin with no items exits 2" "$rc" "2"

python3 - "$REPO/user/shared/skills/z/.provenance.json" <<'PY'
import json, sys
p = sys.argv[1]
d = json.load(open(p))
d["track"] = "release"
json.dump(d, open(p, "w"))
PY
out="$(run bin/adopt --from "$SRC" --path skills/eng/z --to user/shared/skills/z --mode copied --license MIT --no-index --no-check)"
has "adopt warns when a tracked item is pinned without --commit" "$out" "bin/re-pin user/shared/skills/z moves it to its comparison target"

# ----- bin/sources-index -----------------------------------------------------
echo "bin/sources-index"

rm -f "$REPO/SOURCES.md"
out="$(run bin/sources-index --help)"; rc=$?
eq "--help exits 0" "$rc" "0"
has "--help gives the usage" "$out" "Usage: bin/sources-index"
out="$(run bin/sources-index --dry-run)"; rc=$?
eq "an unknown argument exits 2" "$rc" "2"
if [ -e "$REPO/SOURCES.md" ]; then bad "neither of them writes SOURCES.md"; else ok "neither of them writes SOURCES.md"; fi
run bin/sources-index >/dev/null
has "without arguments it writes SOURCES.md" "$(cat "$REPO/SOURCES.md" 2>&1)" '`user/shared/skills/z`'

# ----- bin/check-integrity ---------------------------------------------------
echo "bin/check-integrity"

caller() { # caller <body> — a self-authored skill whose body holds one reference
  mkdir -p "$REPO/user/shared/skills/caller"
  printf -- '---\nname: caller\ndescription: fixture caller\n---\n%s\n' "$1" > "$REPO/user/shared/skills/caller/SKILL.md"
}

out="$(run bin/check-integrity)"; rc=$?
eq "a consistent repo exits 0" "$rc" "0"
has "a consistent repo reports Clean" "$out" "Clean."

caller 'Call the Skill tool with "a" to start.'
out="$(run bin/check-integrity)"; rc=$?
eq "a resolvable quoted Skill tool call passes" "$rc" "0"

caller 'Call the Skill tool with "ghost" to start.'
out="$(run bin/check-integrity)"; rc=$?
eq "an unresolved quoted Skill tool call exits 1" "$rc" "1"
has "an unresolved quoted Skill tool call is named" "$out" 'references skill "ghost" (Skill tool call)'
has "its line number counts the frontmatter" "$out" "user/shared/skills/caller/SKILL.md:5  references"

caller 'Use the `/ghost` skill first.'
out="$(run bin/check-integrity)"; rc=$?
eq "an unresolved /name skill reference exits 1" "$rc" "1"

caller '먼저 `ghost` skill을 부른다.'
out="$(run bin/check-integrity)"; rc=$?
eq "an unresolved name followed by skill and a Korean particle exits 1" "$rc" "1"

caller 'Run `/ghost` first.'
out="$(run bin/check-integrity)"; rc=$?
eq "a bare unresolved /token only warns" "$rc" "0"
has "the warning names the token" "$out" 'unresolved reference `/ghost`'
out="$(run bin/check-integrity --strict)"; rc=$?
eq "--strict turns the warning into a failure" "$rc" "1"

caller 'Then run `/reload-plugins`.'
out="$(run bin/check-integrity --strict)"; rc=$?
eq "a Claude Code built-in is not a skill reference" "$rc" "0"

caller 'Then run `/teach`.'
out="$(run bin/check-integrity --strict)"; rc=$?
eq "a bare name of a skill removed on purpose does not warn" "$rc" "0"

caller 'Use the `/teach` skill first.'
out="$(run bin/check-integrity)"; rc=$?
eq "handing work to a removed skill still exits 1" "$rc" "1"

caller 'See [the notes](missing.md).'
out="$(run bin/check-integrity)"; rc=$?
eq "a broken relative link exits 1" "$rc" "1"

caller 'Call the Skill tool with `a` to start.'
out="$(run bin/check-integrity)"; rc=$?
eq "a resolvable backticked Skill tool call passes" "$rc" "0"

caller 'Call the Skill tool with `ghost` to start.'
out="$(run bin/check-integrity)"; rc=$?
eq "an unresolved backticked Skill tool call exits 1" "$rc" "1"
has "the backticked call is named" "$out" 'references skill "ghost" (Skill tool call)'

caller 'For transitions, see the **a** skill.'
out="$(run bin/check-integrity)"; rc=$?
eq "a resolvable bold skill reference passes" "$rc" "0"

caller 'For transitions, see the **ghost** skill.'
out="$(run bin/check-integrity)"; rc=$?
eq "an unresolved bold skill reference exits 1" "$rc" "1"
has "the bold reference is named" "$out" 'references skill "ghost" (bold or backticked name)'

caller 'Verify with the `ghost` skill.'
out="$(run bin/check-integrity)"; rc=$?
eq "an unresolved backticked skill reference without a slash exits 1" "$rc" "1"
rm -rf "$REPO/user/shared/skills/caller"

echo "bin/check-integrity (template skills)"

tskill() { # tskill <name> <body> — a skill in the fixture template. Its
  # frontmatter name deliberately differs from the directory, as upstreams do.
  mkdir -p "$REPO/project-templates/t/.claude/skills/$1"
  printf -- '---\nname: upstream-%s\ndescription: fixture\n---\n%s\n' "$1" "$2" \
    > "$REPO/project-templates/t/.claude/skills/$1/SKILL.md"
}

tskill helper 'body'
tskill main 'Call the Skill tool with "helper", then with "a".'
out="$(run bin/check-integrity)"; rc=$?
eq "a template skill may call a sibling and a user-scope skill" "$rc" "0"
has "template skills are counted" "$out" "Checked 2 skills in project-templates/t/.claude/skills"

tskill main 'Call the Skill tool with "ghost".'
out="$(run bin/check-integrity)"; rc=$?
eq "an unresolved call in a template skill exits 1" "$rc" "1"
has "the template skill is named" "$out" "project-templates/t/.claude/skills/main/SKILL.md"

tskill main 'For transitions, see the **ghost** skill.'
out="$(run bin/check-integrity)"; rc=$?
eq "an unresolved bold reference in a template skill exits 1" "$rc" "1"

tskill main 'Open `/about`, then see [the notes](missing.md).'
out="$(run bin/check-integrity --strict)"; rc=$?
eq "template skills skip the frontmatter, /token and link checks" "$rc" "0"

tskill main 'body'
caller 'Call the Skill tool with "helper".'
out="$(run bin/check-integrity)"; rc=$?
eq "a user-scope skill cannot resolve a template's skill" "$rc" "1"
rm -rf "$REPO/user/shared/skills/caller" "$REPO/project-templates"

echo "bin/check-integrity (declarations)"

declare_item() { # declare_item <mcp|plugins> <name> <readme-text>
  mkdir -p "$REPO/user/shared/$1/$2"
  printf '%s\n' "$3" > "$REPO/user/shared/$1/$2/README.md"
}
user_plugins() { printf '{"enabledPlugins": {%s}}\n' "$1" > "$REPO/user/shared/settings.json"; }

user_plugins '"good@market": true'
declare_item mcp srv 'Run: claude mcp add --scope user srv https://example.invalid'
declare_item plugins good 'Run: /plugin install good@market'
out="$(run bin/check-integrity --strict)"; rc=$?
eq "complete declarations pass under --strict" "$rc" "0"
has "declarations are counted" "$out" "Checked 1 plugin and 1 MCP server declarations"

declare_item mcp srv 'No command here.'
out="$(run bin/check-integrity)"; rc=$?
eq "an MCP declaration without its command exits 1" "$rc" "1"
has "the missing MCP command is named" "$out" 'declaration lacks its `claude mcp add` command'
declare_item mcp srv 'Run: claude mcp add --scope user srv https://example.invalid'

declare_item plugins good 'No command here.'
out="$(run bin/check-integrity)"; rc=$?
eq "a plugin declaration without its command exits 1" "$rc" "1"
declare_item plugins good 'Run: claude plugin install good@market'
out="$(run bin/check-integrity)"; rc=$?
eq "the claude plugin install form counts as the command" "$rc" "0"

mkdir -p "$REPO/user/shared/plugins/bare"
out="$(run bin/check-integrity)"; rc=$?
eq "a declaration directory without a README exits 1" "$rc" "1"
rm -rf "$REPO/user/shared/plugins/bare"

declare_item plugins idle 'Run: /plugin install idle@market'
out="$(run bin/check-integrity)"; rc=$?
eq "a declared plugin enabled nowhere only warns" "$rc" "0"
has "the idle plugin is named" "$out" "user/shared/plugins/idle:1  declared plugin is not enabled in any settings.json"
user_plugins '"good@market": true, "idle@market": false'
out="$(run bin/check-integrity --strict)"; rc=$?
eq "an entry set to false does not count as enabled" "$rc" "1"
user_plugins '"good@market": true'
mkdir -p "$REPO/project-templates/t/.claude"
printf '{"enabledPlugins": {"idle@market": true}}\n' > "$REPO/project-templates/t/.claude/settings.json"
out="$(run bin/check-integrity --strict)"; rc=$?
eq "enabling it in a template settles the warning" "$rc" "0"

user_plugins '"good@market": true, "stray@market": true'
out="$(run bin/check-integrity)"; rc=$?
eq "a plugin enabled without a declaration only warns" "$rc" "0"
has "the undeclared plugin is named" "$out" "plugin 'stray' is enabled but not declared"
rm -rf "$REPO/user/shared/plugins" "$REPO/user/shared/mcp" "$REPO/user/shared/settings.json" "$REPO/project-templates"

echo "bin/check-integrity (template kinds)"

kind_lists() { # kind_lists <description> <table kinds> <comment> — the three hand-kept lists
  mkdir -p "$REPO/user/shared/skills/apply-project-template"
  {
    printf -- '---\nname: apply-project-template\ndescription: 이 기기의 project template(%s)을 적용한다.\n---\n\n| 단서 | 종류 |\n|---|---|\n' "$1"
    for k in $2; do printf '| `%s.toml` | %s |\n' "$k" "$k"; done
  } > "$REPO/user/shared/skills/apply-project-template/SKILL.md"
  printf '```\nbin/apply-template a   # one of: %s\n```\n' "$3" > "$REPO/README.md"
}

mkdir -p "$REPO/project-templates/_base" "$REPO/project-templates/a" "$REPO/project-templates/b"
kind_lists 'a, b' 'a b' 'a, b'
out="$(run bin/check-integrity --strict)"; rc=$?
eq "lists that name every template kind pass" "$rc" "0"
has "template kinds are counted" "$out" "Checked 2 template kinds"

kind_lists 'a, b' 'a' 'a, b'
out="$(run bin/check-integrity)"; rc=$?
eq "a kind missing from one list exits 1" "$rc" "1"
has "the missing kind and its list are named" "$out" "template kind 'b' missing from the kind table"

kind_lists 'a, b, c' 'a b' 'a, b'
out="$(run bin/check-integrity)"
has "a listed kind with no template is named" "$out" "description lists kind 'c', but project-templates/c/ does not exist"

printf -- '---\nname: apply-project-template\ndescription: reworded\n---\n' > "$REPO/user/shared/skills/apply-project-template/SKILL.md"
out="$(run bin/check-integrity)"
has "a list that can't be found is reported" "$out" "template kind list (description) not found"
rm -rf "$REPO/user/shared/skills/apply-project-template" "$REPO/README.md" "$REPO/project-templates"

echo "bin/check-integrity (ADR prose)"

adr() { mkdir -p "$REPO/docs/adr"; printf '%s\n' "$2" > "$REPO/docs/adr/$1"; } # adr <file> <text>

adr 0116-new.md '# 0116 — title

Prose, then `a; b` in code and "quoted; text" in quotes.

| a → b | c; d |

```
x => y;
```'
out="$(run bin/check-integrity --strict)"; rc=$?
eq "symbols in code, quotes, tables and fences pass" "$rc" "0"

adr 0116-new.md '# 0116 — title

A rule changed; the tool followed.'
out="$(run bin/check-integrity)"; rc=$?
eq "a semicolon in ADR prose exits 1" "$rc" "1"
has "the line and the symbol are named" "$out" "docs/adr/0116-new.md:3  prose uses ';'"

adr 0116-new.md '# 0116 — title'
adr 0115-old.md 'Old prose → kept as written.'
out="$(run bin/check-integrity --strict)"; rc=$?
eq "ADRs before the first checked one are skipped" "$rc" "0"
rm -rf "$REPO/docs"

echo "bin/check-integrity (declared copies)"

mkdir -p "$REPO/rules" "$REPO/claude-ai/skills/s"
rule() { printf '%s\n' "$1" > "$REPO/rules/r.md"; } # rule <text>
rule '# Rule

Keep this. Drop this.

## Part

- item

## Gone

text'
printf '%s\n' '---
name: s
---
# S

## Copied rule

Keep this.

### Part

- item

## After' > "$REPO/claude-ai/skills/s/SKILL.md"
printf '%s\n' '[{"source": "rules/r.md", "copy": "claude-ai/skills/s/SKILL.md", "section": "Copied rule",
  "drop_sections": ["Gone"], "replace": [[" Drop this.", ""]]}]' > "$REPO/claude-ai/copies.json"
out="$(run bin/check-integrity --strict)"; rc=$?
eq "a copy equal to its source after the trims passes" "$rc" "0"

rule '# Rule

Keep this. Drop this.

## Part

- item
- new item

## Gone

text'
out="$(run bin/check-integrity)"; rc=$?
eq "a source changed without its copy exits 1" "$rc" "1"
has "the copy and the differing line are named" "$out" "claude-ai/skills/s/SKILL.md:6  section 'Copied rule' differs from rules/r.md"

rule '# Rule

Keep this.

## Part

- item

## Gone

text'
out="$(run bin/check-integrity)"; rc=$?
eq "a trim no longer in the source exits 1" "$rc" "1"
has "the stale trim is named" "$out" "trim ' Drop this.' is not found once in rules/r.md"
rm -rf "$REPO/rules" "$REPO/claude-ai"

python3 - "$REPO/user/shared/skills/z/.provenance.json" <<'PY'
import json, sys
p = sys.argv[1]
d = json.load(open(p))
d["trak"] = "release"
json.dump(d, open(p, "w"))
PY
out="$(run bin/check-integrity)"; rc=$?
eq "an invalid sidecar exits 1" "$rc" "1"

# ----- install.sh and bin/check-machine --------------------------------------
echo "install.sh and bin/check-machine"

cp "$ROOT/install.sh" "$REPO/"
mkdir -p "$REPO/user/shared/commands" "$REPO/user/shared/agents" "$REPO/user/shared/rules" \
  "$REPO/user/shared/output-styles" "$REPO/user/shared/hooks"
printf 'fixture\n' > "$REPO/user/shared/CLAUDE.md"
for os in mac linux; do
  mkdir -p "$REPO/user/$os/hooks"
  printf '#!/bin/sh\n' > "$REPO/user/$os/statusline-command.sh"
done
plugin() { # plugin <name> — a declared plugin, sidecar included
  declare_item plugins "$1" "Run: /plugin install $1@market"
  printf '{"provenance":[{"source":"self","adopted-as":"inspired-by"}]}\n' > "$REPO/user/shared/plugins/$1/.provenance.json"
}
installed() { mkdir -p "$TMP/home/.claude/plugins"; printf '{"version": 2, "plugins": {%s}}\n' "$1" > "$TMP/home/.claude/plugins/installed_plugins.json"; }
registered() { printf '{"mcpServers": {%s}}\n' "$1" > "$TMP/home/.claude.json"; }

user_plugins '"good@market": true'
plugin good
declare_item mcp srv 'Run: claude mcp add --scope user srv https://example.invalid'

out="$(run bin/check-machine)"; rc=$?
eq "a machine with nothing installed exits 1" "$rc" "1"
has "a missing owned path is named" "$out" "~/.claude/settings.json is missing"

out="$(run ./install.sh)"
has "install.sh prints the command for a declared plugin" "$out" "  /plugin install good@market"
has "install.sh lists a declared MCP server" "$out" "  - srv"
has "install.sh points to the per-machine setup" "$out" "docs/machine-setup.md"
out="$(run bin/check-machine)"; rc=$?
lacks "install.sh links every owned path" "$out" "is missing"
eq "missing plugins and MCP servers still exit 1" "$rc" "1"
has "an enabled plugin that is not installed is an error" "$out" "plugin good@market is enabled at user scope but not installed"
has "a declared MCP server that is not registered is an error" "$out" "MCP server srv is declared but not registered at user scope"

installed '"good@market": [{"scope": "user"}]'
registered '"srv": {"type": "http", "headers": {"Authorization": "Bearer SECRET-VALUE"}}'
out="$(run bin/check-machine)"; rc=$?
eq "a machine matching the repo exits 0" "$rc" "0"
lacks "a matching machine reports no errors" "$out" "ERRORS"
lacks "secret values never reach the output" "$out" "SECRET-VALUE"
has "uncommitted changes are a warning" "$out" "uncommitted change"
has "a missing upstream branch is a warning" "$out" "no upstream branch is set"
out="$(run bin/check-machine --strict)"; rc=$?
eq "--strict fails on those warnings" "$rc" "1"

installed '"good@market": [{"scope": "user"}], "extra@market": [{"scope": "user"}]'
registered '"srv": {}, "rogue": {}'
out="$(run bin/check-machine)"; rc=$?
eq "undeclared plugins and MCP servers only warn" "$rc" "0"
has "the undeclared plugin is named" "$out" "plugin extra@market is installed at user scope but not declared"
has "the undeclared MCP server is named" "$out" "MCP server rogue is registered but not declared"
installed '"good@market": [{"scope": "user"}], "side@market": [{"scope": "project", "projectPath": "/elsewhere"}]'
registered '"srv": {}'
out="$(run bin/check-machine)"
lacks "a plugin installed only at project scope is not reported as undeclared" "$out" "plugin side@market"
installed '"good@market": [{"scope": "user"}]'

plugin proj
mkdir -p "$REPO/project-templates/t/.claude"
printf '{"enabledPlugins": {"proj@market": true}}\n' > "$REPO/project-templates/t/.claude/settings.json"
out="$(run bin/check-machine)"; rc=$?
eq "a plugin enabled only in a template need not be installed" "$rc" "0"

user_plugins '"good@market": true, "off@market": false'
plugin off
out="$(run bin/check-machine)"; rc=$?
eq "a plugin switched off need not be installed" "$rc" "0"

user_plugins '"good@market": true, "ghost@market": true'
out="$(run bin/check-machine)"; rc=$?
eq "an enabled plugin with no declaration must still be installed" "$rc" "1"
has "the undeclared, uninstalled plugin is named" "$out" "plugin ghost@market is enabled at user scope but not installed"

user_plugins '"good@market": true, "plain@market": true'
declare_item plugins plain 'Run: /plugin install plain@market'
out="$(run bin/check-machine)"; rc=$?
eq "a declaration without a sidecar is still checked" "$rc" "1"
installed '"good@market": [{"scope": "user"}], "plain@market": [{"scope": "user"}]'
out="$(run bin/check-machine)"; rc=$?
eq "once installed, the sidecar-less declaration passes" "$rc" "0"
lacks "and it is not reported as undeclared" "$out" "plugin plain@market is installed at user scope but not declared"
installed '"good@market": [{"scope": "user"}]'
rm -rf "$REPO/user/shared/plugins/plain"
user_plugins '"good@market": true'

rm "$TMP/home/.claude/rules"
ln -s "$TMP/elsewhere" "$TMP/home/.claude/rules"
out="$(run bin/check-machine)"; rc=$?
eq "an owned path linked somewhere else exits 1" "$rc" "1"
has "the stray link is named" "$out" "~/.claude/rules points to"
run ./install.sh >/dev/null

mv "$REPO/user/shared/output-styles" "$REPO/user/shared/output-styles.moved"
out="$(run bin/check-machine)"; rc=$?
eq "a link whose target left the repo exits 1" "$rc" "1"
has "the dangling link is named" "$out" "which is missing from this repo"
mv "$REPO/user/shared/output-styles.moved" "$REPO/user/shared/output-styles"

rm "$TMP/home/.claude/CLAUDE.md"
printf 'local copy\n' > "$TMP/home/.claude/CLAUDE.md"
out="$(run bin/check-machine)"; rc=$?
eq "an owned path replaced by a plain file exits 1" "$rc" "1"
has "the replaced path is named" "$out" "~/.claude/CLAUDE.md exists but is not a symlink into this repo"
run ./install.sh >/dev/null

# A declared claude.ai skill must sync back from claude.ai and match its source.
mkdir -p "$REPO/claude-ai/skills/rev/references" "$REPO/claude-ai/skills/rev/evals/c"
printf -- '---\nname: rev\n---\nbody\n' > "$REPO/claude-ai/skills/rev/SKILL.md"
printf 'rule\n' > "$REPO/user/shared/rules/r.md"
ln -s ../../../../user/shared/rules/r.md "$REPO/claude-ai/skills/rev/references/r.md"
printf 'test only\n' > "$REPO/claude-ai/skills/rev/evals/c/prompt.md"
out="$(run bin/check-machine)"; rc=$?
eq "a declared claude.ai skill that has not synced exits 1" "$rc" "1"
has "the unsynced claude.ai skill is named" "$out" "claude.ai skill rev is declared but has not synced"
synced="$TMP/home/.claude/skills/synced/acct/rev"
mkdir -p "$synced/references"
cp "$REPO/claude-ai/skills/rev/SKILL.md" "$synced/"
printf 'old rule\n' > "$synced/references/r.md"
out="$(run bin/check-machine)"; rc=$?
eq "a synced claude.ai skill that differs only warns" "$rc" "0"
has "the differing file is named through the symlink" "$out" "claude.ai skill rev differs from its source in references/r.md"
cp "$REPO/user/shared/rules/r.md" "$synced/references/r.md"
out="$(run bin/check-machine)"
lacks "a matching synced skill passes, and evals/ is not compared" "$out" "claude.ai skill rev"
# Newer Claude Code syncs an upload as a plugin, adding a generation per upload.
# The older-layout copy above still matches, so a warning below comes from the plugin copy.
plugin="$TMP/home/.claude/plugins/synced/acct"
sync_gen() {  # sync_gen <dir> <content of references/r.md>
  mkdir -p "$plugin/$1/skills/rev/references"
  cp "$REPO/claude-ai/skills/rev/SKILL.md" "$plugin/$1/skills/rev/"
  printf '%s\n' "$2" > "$plugin/$1/skills/rev/references/r.md"
}
sync_gen rev 'old rule'
out="$(run bin/check-machine)"
has "a plugin copy is compared instead of the older layout" "$out" "claude.ai skill rev differs from its source in references/r.md"
sync_gen 'rev~g2' 'rule'
out="$(run bin/check-machine)"
lacks "only the newest generation is compared" "$out" "claude.ai skill rev"
sync_gen 'rev~g10' 'old rule'
out="$(run bin/check-machine)"
has "generations order by number, not as text" "$out" "claude.ai skill rev differs from its source in references/r.md"
sync_gen 'rev~g10' 'rule'
mkdir -p "$plugin/rev-old~g99/skills/rev"
printf 'other\n' > "$plugin/rev-old~g99/skills/rev/SKILL.md"
out="$(run bin/check-machine)"
lacks "another plugin whose name starts with the skill's is not a generation" "$out" "claude.ai skill rev"
mkdir -p "$plugin/rev~g11/skills/rev"
out="$(run bin/check-machine)"
has "a newest generation without SKILL.md is reported, not passed over" "$out" "claude.ai skill rev has no SKILL.md in its newest synced generation"
rm -rf "$plugin"/rev "$plugin"/rev~*
out="$(run bin/check-machine)"
lacks "with only other plugins synced, the older layout is read" "$out" "claude.ai skill rev"
rm -rf "$TMP/home/.claude/plugins/synced"
rm "$REPO/user/shared/rules/r.md"
out="$(run bin/check-machine)"; rc=$?
eq "a broken link in a claude.ai skill exits 1" "$rc" "1"
has "the broken link is named" "$out" "claude-ai/skills/rev/references/r.md is a broken link"
rm -rf "$REPO/claude-ai" "$TMP/home/.claude/skills/synced"

# With everything committed and pushed, the machine is fully reproduced.
git_clean init -q --bare "$TMP/remote.git"
git_clean -C "$REPO" add -A
git_clean -C "$REPO" commit -q -m base
git_clean -C "$REPO" remote add origin "$TMP/remote.git"
git_clean -C "$REPO" push -q -u origin main
out="$(run bin/check-machine --strict)"; rc=$?
eq "a reproduced machine passes --strict" "$rc" "0"
has "a reproduced machine reports Clean" "$out" "Clean."

git_clean -C "$REPO" commit -q --allow-empty -m ahead
out="$(run bin/check-machine)"; rc=$?
eq "an unpushed commit only warns" "$rc" "0"
has "the unpushed commit is counted" "$out" "1 commit not on origin/main"

echo "uninstall.sh"

cp "$ROOT/uninstall.sh" "$REPO/"
printf 'mine\n' > "$TMP/home/.claude/notes.txt"
# $TMP can hold a doubled slash (macOS TMPDIR ends in one), which the link
# targets do not, so match on the normalized path.
repo_path="$(cd "$REPO" && pwd)"
repo_links() { find "$TMP/home/.claude" -maxdepth 2 -type l -lname "$repo_path/*" | wc -l | tr -d ' '; }
eq "before uninstall, every owned path links into the repo" "$(repo_links)" "10"
out="$(run ./uninstall.sh)"
has "uninstall.sh prints the command to remove a declared plugin" "$out" "  /plugin uninstall good@market"
eq "uninstall.sh removes every link into the repo" "$(repo_links)" "0"
if [ -f "$TMP/home/.claude/CLAUDE.md" ] && [ ! -L "$TMP/home/.claude/CLAUDE.md" ]; then
  ok "uninstall.sh restores the file install.sh backed up"
else
  bad "uninstall.sh restores the file install.sh backed up"
fi
if [ -f "$TMP/home/.claude/notes.txt" ]; then ok "uninstall.sh leaves other files alone"; else bad "uninstall.sh leaves other files alone"; fi

# Directories are backed up too, and the newest backup is the one named last,
# whatever its modification time.
UN="$TMP/uninstall-home"
mkdir -p "$UN/.claude/skills/mine" "$UN/.claude/agents"
printf 'mine\n' > "$UN/.claude/skills/mine/SKILL.md"
HOME="$UN" "$REPO/install.sh" >/dev/null 2>&1
printf 'old\n' > "$UN/.claude/CLAUDE.md.backup-20250101-000000"
printf 'new\n' > "$UN/.claude/CLAUDE.md.backup-20260101-000000"
touch -t 202001010000 "$UN/.claude/CLAUDE.md.backup-20260101-000000"
out="$(HOME="$UN" "$REPO/uninstall.sh" 2>&1)"; rc=$?
eq "uninstall.sh finishes when a backup is a directory" "$rc" "0"
has "it counts every backup it restored" "$out" "3 backups restored"
eq "it restores a directory with its contents" "$(cat "$UN/.claude/skills/mine/SKILL.md" 2>&1)" "mine"
if [ -d "$UN/.claude/agents" ] && [ ! -L "$UN/.claude/agents" ]; then ok "it restores an empty directory"; else bad "it restores an empty directory"; fi
eq "it restores the backup made last" "$(cat "$UN/.claude/CLAUDE.md" 2>&1)" "new"

# ----- bin/apply-template ----------------------------------------------------
echo "bin/apply-template"

T="$REPO/project-templates"
mkdir -p "$T/_base/.claude/agents" "$T/web/.claude/skills/s"
printf '# {{PROJECT_NAME}}\nbase\n' > "$T/_base/CLAUDE.md"
printf '{}\n' > "$T/_base/.claude/settings.json"
printf '# 상태\n\n갱신: {{TODAY}}\n' > "$T/_base/STATUS.md"
: > "$T/_base/.claude/agents/.gitkeep"
printf '.claude/settings.local.json\n' > "$T/_base/.gitignore.snippet"
printf '# {{PROJECT_NAME}}\nweb\n' > "$T/web/CLAUDE.md"
printf '{"enabledPlugins": {"lsp@market": true, "off@market": false}}\n' > "$T/web/.claude/settings.json"
printf 'skill\n' > "$T/web/.claude/skills/s/SKILL.md"
printf '{}\n' > "$T/web/.claude/skills/s/.provenance.json"
printf '.claude/settings.local.json\n\n# media\n*.mp4\n' > "$T/web/.gitignore.snippet"
# The skill reaches the script through a symlink in its own folder.
mkdir -p "$TMP/skill"
ln -s "$REPO/bin/apply-template" "$TMP/skill/apply-template"

P="$TMP/projects/site"
mkdir -p "$P"
printf 'node_modules/\n.claude/settings.local.json\n' > "$P/.gitignore"
printf 'rules\n' > "$P/AGENTS.md"
out="$("$TMP/skill/apply-template" web "$P" 2>&1)"; rc=$?
eq "run through a symlink, it finds the templates and applies one" "$rc" "0"
has "the kind's CLAUDE.md replaces the base one" "$(cat "$P/CLAUDE.md")" "web"
if [ -f "$P/.claude/agents/.gitkeep" ]; then ok "base files are copied too"; else bad "base files are copied too"; fi
eq "provenance sidecars are not copied" "$(find "$P" -name .provenance.json | wc -l | tr -d ' ')" "0"
if [ -e "$P/.gitignore.snippet" ]; then bad "the snippet is not copied as a file"; else ok "the snippet is not copied as a file"; fi
eq "a .gitignore line already there is not added again" "$(grep -c '^.claude/settings.local.json$' "$P/.gitignore")" "1"
has "the kind's snippet is appended" "$(cat "$P/.gitignore")" "*.mp4"
eq "an existing AGENTS.md is imported on the first line" "$(head -1 "$P/CLAUDE.md")" "@AGENTS.md"
has "the placeholder becomes the directory name" "$(cat "$P/CLAUDE.md")" "# site"
eq "the STATUS.md date becomes today's" "$(sed -n 3p "$P/STATUS.md")" "갱신: $(date +%Y-%m-%d)"
has "enabled plugins are listed for installing" "$out" "Install these plugins at project scope: lsp@market"
lacks "disabled plugins are not listed" "$out" "off@market"

P="$TMP/projects/other"
mkdir -p "$P"
out="$("$TMP/skill/apply-template" t "$P" --name Named 2>&1)"; rc=$?
eq "a kind with only settings applies" "$rc" "0"
eq "without AGENTS.md the title stays first, named by --name" "$(head -1 "$P/CLAUDE.md")" "# Named"
eq "a kind without a snippet appends the base one" "$(cat "$P/.gitignore")" ".claude/settings.local.json"

P="$TMP/projects/taken"
mkdir -p "$P"
printf 'mine\n' > "$P/CLAUDE.md"
out="$("$TMP/skill/apply-template" web "$P" 2>&1)"; rc=$?
eq "an existing file stops the copy with exit 1" "$rc" "1"
has "the file in the way is named" "$out" "CLAUDE.md already exists"
if [ -e "$P/.claude" ]; then bad "nothing is copied when a file is in the way"; else ok "nothing is copied when a file is in the way"; fi

P="$TMP/projects/linked"
mkdir -p "$P/.claude" "$TMP/elsewhere-skills"
ln -s "$TMP/elsewhere-skills" "$P/.claude/skills"
out="$("$TMP/skill/apply-template" web "$P" 2>&1)"; rc=$?
eq "a symlink on the way stops the copy with exit 1" "$rc" "1"
has "the symlink is named" "$out" ".claude/skills is a symlink"
eq "nothing is written through the symlink" "$(ls -A "$TMP/elsewhere-skills" | wc -l | tr -d ' ')" "0"

# A failure partway is undone (ADR 0201).
P="$TMP/projects/readonly"
mkdir -p "$P/.claude/skills"
printf 'mine\n' > "$P/.claude/mine"
chmod 555 "$P/.claude/skills"
out="$("$TMP/skill/apply-template" web "$P" 2>&1)"; rc=$?
chmod 755 "$P/.claude/skills"
eq "a failed copy that was undone exits 1" "$rc" "1"
has "the reason for the failure is printed" "$out" "PermissionError"
eq "only what was there before is left" "$(cd "$P" && find . | sort | tr '\n' ' ')" ". ./.claude ./.claude/mine ./.claude/skills "
"$TMP/skill/apply-template" web "$P" >/dev/null 2>&1; rc=$?
eq "after the cause is fixed, the same command applies" "$rc" "0"

# Broken settings fail in the last step, after .gitignore is written.
mkdir -p "$T/broken/.claude"
printf '{\n' > "$T/broken/.claude/settings.json"
P="$TMP/projects/late"
mkdir -p "$P"
printf 'mine' > "$P/.gitignore"
"$TMP/skill/apply-template" broken "$P" >/dev/null 2>&1; rc=$?
eq "a failure in the last step exits 1" "$rc" "1"
eq "an existing .gitignore is restored" "$(cat "$P/.gitignore")" "mine"
eq "nothing else is left after a late failure" "$(ls -A "$P")" ".gitignore"
P="$TMP/projects/late-new"
mkdir -p "$P"
"$TMP/skill/apply-template" broken "$P" >/dev/null 2>&1
eq "a .gitignore the run created is removed" "$(ls -A "$P" | wc -l | tr -d ' ')" "0"
out="$(python3 - "$REPO/bin/apply-template" "$P" 2>&1 <<'PY'
import importlib.machinery, importlib.util, pathlib, sys
sys.dont_write_bytecode = True
loader = importlib.machinery.SourceFileLoader("apply_template", sys.argv[1])
mod = importlib.util.module_from_spec(importlib.util.spec_from_loader("apply_template", loader))
loader.exec_module(mod)
real = pathlib.Path.unlink
def unlink(self, *a, **k):
    if self.name == "STATUS.md":
        raise PermissionError(13, "Permission denied")
    return real(self, *a, **k)
pathlib.Path.unlink = unlink
sys.argv = ["apply-template", "broken", sys.argv[2]]
sys.exit(mod.main())
PY
)"; rc=$?
eq "an undo that fails exits 3" "$rc" "3"
has "the path left behind is named" "$out" "STATUS.md (Permission denied)"
eq "the rest is still undone" "$(ls -A "$P")" "STATUS.md"
rm -r "$T/broken"

out="$("$TMP/skill/apply-template" _base "$TMP/projects/site" 2>&1)"; rc=$?
eq "the base template is not a kind" "$rc" "2"
has "the kinds are listed" "$out" "choose one of: t, web"
has "--help gives the copy rules" "$("$TMP/skill/apply-template" --help)" "What it copies:"

# ----- bin/suggest-setting ---------------------------------------------------
echo "bin/suggest-setting"

# The skill reaches the script through a symlink in its own folder, and runs it
# from the project the suggestion comes from.
ln -s "$REPO/bin/suggest-setting" "$TMP/skill/suggest-setting"
suggest() { (cd "$TMP/projects/site" && "$TMP/skill/suggest-setting" "$@") 2>&1; }
inbox_count() { find "$REPO/inbox" -name '*.md' 2>/dev/null | wc -l | tr -d ' '; }
# This repo's SessionStart hook reads the files the script writes.
mkdir -p "$REPO/.claude/hooks"
cp "$ROOT/.claude/hooks/inbox-notice.py" "$REPO/.claude/hooks/"
notice() { printf '{}' | python3 "$REPO/.claude/hooks/inbox-notice.py" 2>&1; }

eq "the inbox hook is silent while there is no inbox" "$(notice)" ""

out="$(printf '## 관찰\nthe skill skipped a step\n' | suggest --title "Fix the tdd skill" --target skills/tdd/SKILL.md)"; rc=$?
eq "run through a symlink, it records a suggestion" "$rc" "0"
eq "the suggestion is one file in the repo's inbox" "$(inbox_count)" "1"
f="$(find "$REPO/inbox" -name '*.md' | head -1)"
has "the printed path names the file" "$out" "$(basename "$f")"
s="$(cat "$f")"
eq "the title is the heading" "$(head -1 "$f")" "# Fix the tdd skill"
has "the current directory is recorded as the origin" "$s" "projects/site"
has "each target is recorded" "$s" "- 대상: skills/tdd/SKILL.md"
has "the body from stdin is kept" "$s" "the skill skipped a step"
has "the inbox hook reports the count" "$(notice)" "설정 건의 1건"

out="$(printf 'body\n' | suggest --title " ")"; rc=$?
eq "a blank title is a usage error" "$rc" "2"
out="$(printf 'body\n' | suggest --title $'two\nlines')"; rc=$?
eq "a title of two lines is a usage error" "$rc" "2"
out="$(printf '' | suggest --title "Empty")"; rc=$?
eq "an empty body is a usage error" "$rc" "2"
eq "nothing is written for a usage error" "$(inbox_count)" "1"

# A session looks for a suggestion on the same setting, then continues it in a new file.
name="$(basename "$f")"
l="$(suggest --list)"; rc=$?
eq "--list exits 0" "$rc" "0"
has "--list prints each suggestion's file" "$l" "$name"
has "--list prints the title" "$l" "# Fix the tdd skill"
has "--list prints the targets" "$l" "- 대상: skills/tdd/SKILL.md"
out="$(suggest --list --title "Mixed")"; rc=$?
eq "--list with another option is a usage error" "$rc" "2"
out="$(printf 'more\n' | suggest --title "More on tdd" --follows "$name")"; rc=$?
eq "--follows records a suggestion" "$rc" "0"
has "the suggestion it continues is recorded" "$(cat "$out")" "- 이어서: $name"
has "--list prints what a suggestion continues" "$(suggest --list)" "- 이어서: $name"
out="$(printf 'more\n' | suggest --title "Lost" --follows "no-such.md")"; rc=$?
eq "--follows a file not in the inbox is a usage error" "$rc" "2"
out="$(printf 'body\n' | suggest)"; rc=$?
eq "a missing title is a usage error" "$rc" "2"
eq "only the continuing suggestion was added" "$(inbox_count)" "2"

# Take the name for every second the next run can land in, so it has to number its file.
for stem in $(python3 -c 'import time; t = time.time(); print(" ".join(time.strftime("%Y%m%d-%H%M%S", time.localtime(t + i)) for i in range(5)))'); do
  : > "$REPO/inbox/$stem-taken.md"
done
printf 'again\n' | suggest --title "Taken" >/dev/null
eq "a name already taken gets a number" "$(find "$REPO/inbox" -name '*-taken-2.md' | wc -l | tr -d ' ')" "1"

# ----- cloud/ ----------------------------------------------------------------
echo "cloud/"

# The pasted script clones from GitHub, so a git config rewrites that URL to a local repo.
CLOUD="$TMP/cloud-repo"
mkdir -p "$CLOUD/user/shared/rules"
cp -R "$ROOT/cloud" "$CLOUD/"
cp "$ROOT/user/shared/CLAUDE.md" "$CLOUD/user/shared/"
cp "$ROOT"/user/shared/rules/*.md "$CLOUD/user/shared/rules/"
git_clean -C "$CLOUD" init -q -b main
git_clean -C "$CLOUD" add -A
git_clean -C "$CLOUD" commit -q -m cloud
cloud_setup() { # cloud_setup <home> <repo-url>
  mkdir -p "$1"
  HOME="$1" TMPDIR="$TMP/tmp" GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_COUNT=1 \
    GIT_CONFIG_KEY_0="url.$2.insteadOf" \
    GIT_CONFIG_VALUE_0="https://github.com/ckyeon/claude-code-settings.git" \
    bash "$ROOT/cloud/environment-setup.sh" 2>&1
}
cloud_setup "$TMP/cloud-home" "file://$CLOUD" >/dev/null; rc=$?
eq "the setup script exits 0" "$rc" "0"
eq "it copies exactly the listed files" \
  "$(cd "$TMP/cloud-home/.claude" && find . -type f | sort | tr '\n' ' ')" \
  "./CLAUDE.md ./rules/adr.md ./rules/korean-writing.md ./rules/status-file.md "
if cmp -s "$ROOT/user/shared/CLAUDE.md" "$TMP/cloud-home/.claude/CLAUDE.md"; then
  ok "the copy equals its source"
else
  bad "the copy equals its source"
fi
cloud_setup "$TMP/cloud-fail" "file://$TMP/no-such-repo" >/dev/null; rc=$?
eq "a failed clone still exits 0" "$rc" "0"
has "a failed clone leaves a notice" "$(cat "$TMP/cloud-fail/.claude/CLAUDE.md")" "could not be installed"
mkdir -p "$TMP/cloud-linked/.claude"
ln -s "$CLOUD/user/shared/CLAUDE.md" "$TMP/cloud-linked/.claude/CLAUDE.md"
out="$(HOME="$TMP/cloud-linked" bash "$ROOT/cloud/install.sh" 2>&1)"; rc=$?
eq "a machine linked by install.sh is refused" "$rc" "1"
has "the refusal says why" "$out" "for cloud sessions only"
out="$(cloud_setup "$TMP/cloud-linked" "file://$CLOUD")"; rc=$?
eq "the setup script refuses a linked machine too" "$rc" "1"
if cmp -s "$ROOT/user/shared/CLAUDE.md" "$CLOUD/user/shared/CLAUDE.md"; then
  ok "it leaves the linked source as it was"
else
  bad "it leaves the linked source as it was"
fi
mkdir -p "$TMP/cloud-rules/.claude"
ln -s "$CLOUD/user/shared/rules" "$TMP/cloud-rules/.claude/rules"
HOME="$TMP/cloud-rules" bash "$ROOT/cloud/install.sh" >/dev/null 2>&1; rc=$?
eq "a linked rules directory is refused" "$rc" "1"
cloud_setup "$TMP/cloud-rules" "file://$CLOUD" >/dev/null; rc=$?
eq "the setup script refuses a linked rules directory too" "$rc" "1"
eq "it writes no notice there" "$(ls "$TMP/cloud-rules/.claude")" "rules"

# The clone works, but a listed file is missing from it.
git_clean -C "$CLOUD" rm -q user/shared/rules/status-file.md
git_clean -C "$CLOUD" commit -q -m "drop a rule"
cloud_setup "$TMP/cloud-partial" "file://$CLOUD" >/dev/null; rc=$?
eq "a failed copy still exits 0" "$rc" "0"
has "a failed copy leaves a notice" "$(cat "$TMP/cloud-partial/.claude/CLAUDE.md")" "could not be installed"

# ----- Summary ---------------------------------------------------------------
echo ""
echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
