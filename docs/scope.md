# Scope: what this repo manages

This is the single list of what sits at which level. The rule for classifying something new is in [`CLAUDE.md`](../CLAUDE.md) § "Scope", and [`GLOSSARY.md`](../GLOSSARY.md) defines the terms.

- **Owned**: the file in this repo is the setting that applies. `install.sh` symlinks it into `~/.claude/`.
- **Declared**: this repo lists the item and how to create it. You carry that out by hand.
- **Out of scope**: this repo neither stores nor checks it.

## Owned and declared

| Item | Level | In this repo | Reaches a machine by |
|---|---|---|---|
| Global instructions | owned | `user/shared/CLAUDE.md` | symlink |
| Settings | owned | `user/shared/settings.json` | symlink |
| Skills, commands, agents, rules, output styles | owned | `user/shared/<kind>/` | symlink |
| Hooks | owned | `user/shared/hooks/`, `user/<os>/hooks/` | symlink |
| Status line scripts | owned | `user/<os>/` | symlink |
| Project templates | owned | `project-templates/` | `bin/apply-template`, once per project |
| This repo's own project config | owned | `.claude/`, `CLAUDE.md` | cloning the repo |
| Plugins | declared | `user/shared/plugins/<name>/`, `enabledPlugins` in `settings.json` | `/plugin install` |
| MCP servers | declared | `user/shared/mcp/<name>/README.md` | `claude mcp add` |
| claude.ai skills | declared | `claude-ai/skills/<name>/`, steps in [`claude-ai/README.md`](../claude-ai/README.md) | uploading a zip in claude.ai, which syncs it into Claude Code |
| claude.ai personal instructions | declared | `claude-ai/instructions.md`, steps in [`claude-ai/README.md`](../claude-ai/README.md) | pasting it into claude.ai's account settings |
| Global instructions in cloud sessions | declared | `cloud/`, steps in [`cloud/README.md`](../cloud/README.md) | pasting `cloud/environment-setup.sh` into a cloud environment, which copies the files when it builds its cache |
| ego-browser skill | declared | [`machine-setup.md`](machine-setup.md) § "ego lite" | installing the ego lite app |
| herdr session hook | declared | its `SessionStart` entry in `user/shared/settings.json`, steps in [`machine-setup.md`](machine-setup.md) § "herdr" | `herdr integration install claude` |
| Video and audio tools | declared | [`machine-setup.md`](machine-setup.md) § "Video and audio tools" | its commands, once per machine |
| Slides preview tools | declared | [`machine-setup.md`](machine-setup.md) § "Slides preview" | its commands, once per machine |
| Knowledge base paths | declared | [`machine-setup.md`](machine-setup.md) § "Knowledge bases" | `export` lines in the shell profile, once per machine |
| Secret names and where each goes | declared | [`SECRETS.md`](SECRETS.md) | entering each value by hand |

No keybindings file exists yet. Once one is created it is owned, and it joins `list_owned_links` in `lib/common.sh`.

## Out of scope

- **Installed plugin versions.** The plugin CLI updates them on its own schedule. A sidecar pin records the upstream point last reviewed, not the version installed.
- **Secret values.** They are entered per machine and never committed.
- **`~/.claude.json`.** It holds MCP registrations with their keys and per-project state.
- **Memory** (`~/.claude/projects/*/memory/`). It is per-machine working state. A lesson that must survive a machine change belongs in an owned file such as `CLAUDE.md` or a rule.
- **History, caches, sessions, telemetry**, and the plugin CLI's state under `~/.claude/plugins/`.
- **Skills, plugins, and connectors synced from claude.ai**, plus Claude in Chrome and computer use. They follow the account on sign-in. The skills under `claude-ai/skills/` are the exception: they are declared.
- **Claude Duet.** It runs on the claude.ai account and uses the account's memory, skills, and connectors, so the skills under `claude-ai/skills/` already reach it. Its own "Rules and instructions" setting holds which steps it may take without asking.
- **Each project's own `.claude/` and `CLAUDE.md`**, including a project copied from a template. That project's repo owns them.
- **`settings.local.json`.** It is the per-machine override by design.
- **Skill eval work** (`.eval-work/`). Drafts and eval workspaces kept out of the session scratchpad, which gets cleaned. It is gitignored, and nothing in it is needed to reproduce a machine.
- **The suggestion inbox** (`inbox/`). Sessions in other projects write it through `bin/suggest-setting`, and it is gitignored. A suggestion lasts until it is processed here, and the change it leads to is recorded in an ADR.
- **Codex configuration.**
