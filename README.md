# claude-code-settings

Personal Claude Code settings for macOS and Linux, kept in one repo and symlinked into `~/.claude/`.

The goal is **reproduction**: a new machine reaches the same Claude Code environment from this repo and its docs alone. [`docs/scope.md`](docs/scope.md) lists what the repo manages and what it leaves out.

## Set up a new machine

You need Bash 3.2+, Python 3, and macOS or Linux. The Linux side has not been verified on a real machine yet.

1. **Link the settings files.** A file already in the way is backed up as `<name>.backup-YYYYMMDD-HHMMSS`.

   ```bash
   git clone <this-repo>
   cd claude-code-settings
   ./install.sh
   ```

2. **Sign in.** Start `claude` and sign in. The skills, plugins, and connectors synced from claude.ai arrive with the account.
3. **Install the plugins.** Run the `/plugin` lines `install.sh` printed inside a Claude Code session.
4. **Register the MCP servers.** For each name `install.sh` listed, run the `claude mcp add` command in `user/shared/mcp/<name>/README.md`.
5. **Set up the remaining tools.** [`docs/machine-setup.md`](docs/machine-setup.md) covers ego lite, herdr, the Slides preview, and the knowledge base paths.
6. **Enter the secrets.** [`docs/SECRETS.md`](docs/SECRETS.md) lists each one and where it goes. Earlier steps ask for some of them as you go.
7. **Confirm.** The machine is reproduced when this reports no errors. It does not check steps 5 and 6, so go over those yourself.

   ```bash
   bin/check-machine
   ```

To pick up later changes on a machine that is already set up, run `git pull && ./install.sh`. Running `install.sh` again is safe.

## Change a setting

Edit the files under `user/`. They are symlinked, so a change applies without running `install.sh` again. The exceptions are `user/shared/plugins/` and `user/shared/mcp/`, which only declare what to install.

- `user/shared/` holds what is the same on every machine: `CLAUDE.md`, `settings.json`, skills, hooks, rules, and so on.
- `user/mac/` and `user/linux/` hold the status line scripts and hooks for one OS.

To add a skill, create `user/shared/skills/<name>/SKILL.md`.

To add a hook, put the script in `user/shared/hooks/`, or in `user/mac/hooks/` and `user/linux/hooks/` when it differs by OS, and make it executable with `chmod +x`. Then register it in `user/shared/settings.json` as `~/.claude/hooks/shared/<name>` or `~/.claude/hooks/os/<name>`. The `os` path leads to the right OS's file.

To take a skill, plugin, or other item from another repo, use `bin/adopt`, which records where it came from. See [`docs/PROVENANCE.md`](docs/PROVENANCE.md). `bin/check-updates` tells whether such items are behind their source, and `bin/check-integrity` whether they still work. See [`CLAUDE.md`](CLAUDE.md) § "Workflows".

## Use a project template

In a new project, Claude offers the matching template by itself. For an existing project, ask Claude to apply one. By hand, from the project's directory:

```bash
<path-to-claude-code-settings>/bin/apply-template nodejs   # one of: nodejs, nextjs, python, go, rust, phaser, video, cpp
claude plugin install <plugin>@<marketplace> --scope project   # for each plugin it lists
```

Then fill in the sections of the new `CLAUDE.md` and commit `CLAUDE.md`, `STATUS.md`, `.claude`, and `.gitignore`.

The command copies nothing if a file it would write already exists. `bin/apply-template --help` has the full copy rules.

## Uninstall

```bash
./uninstall.sh
```

This removes only the symlinks that point into this repo, and restores the most recent backup of each.

## Troubleshooting

- **Broken symlink in `~/.claude/`**: the repo was moved or deleted. Move it back, or clone it again and run `./install.sh`.
- **`settings.json` not loading**: check that `readlink ~/.claude/settings.json` points into this repo, then validate the JSON with `python3 -m json.tool < ~/.claude/settings.json`.
- **Status line missing**: run `chmod +x user/{mac,linux}/statusline-command.sh`, then `./install.sh`.

## More documents

- [`CLAUDE.md`](CLAUDE.md): repo layout and maintenance workflows, written for Claude
- [`STATUS.md`](STATUS.md): what works now and what is left to do
- [`docs/scope.md`](docs/scope.md): what is owned, declared, and out of scope
- [`docs/adr/`](docs/adr/): the record of every decision
- [`SOURCES.md`](SOURCES.md): items taken from other repos
- [`claude-ai/README.md`](claude-ai/README.md): claude.ai skills and personal instructions
- [`cloud/README.md`](cloud/README.md): global instructions in cloud sessions
- [`evals/README.md`](evals/README.md): testing whether the settings still change behavior
