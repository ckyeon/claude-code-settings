# Per-machine setup

`install.sh`, `/plugin install`, and `claude mcp add` do not cover the items below. Set them up after `./install.sh`. Every Mac needs the herdr step, because its hook is in the shared `settings.json`. The others are needed only if you use them. `bin/check-machine` does not check them.

## ego lite

Install [ego lite](https://lite.ego.app/) and finish its onboarding. The app links `~/.claude/skills/ego-browser` to the skill inside the app, so the link lands in `user/shared/skills/` and is gitignored.

Install it after `./install.sh`, because `install.sh` moves an existing `~/.claude/skills/` aside and the link would go with it.

## herdr

Run this on each Mac, even one where you don't use herdr. Without it, every session there starts with a hook error for the missing script.

```bash
herdr integration install claude
```

The hook runs `~/.claude/hooks/herdr-agent-state.sh`, a script herdr writes and updates on its own. Its entry in `settings.json` keeps herdr's absolute path under `/Users/ckyeon`, because herdr finds its entry by the exact command string and would add a second one for any other spelling.

This hook serves only the herdr TUI. The Herdr desktop app needs no hook, because Claude Code reports its own status to herdr-core through OSC 7501.

## Video and audio tools

The user-scope skills `ffmpeg-recipes` and `edit-by-transcript` use `ffmpeg-full`, `auto-editor`, and a whisper model. [`setup.md`](../user/shared/skills/ffmpeg-recipes/references/setup.md) has the commands. To see what a machine lacks:

```bash
bash ~/.claude/skills/ffmpeg-recipes/scripts/check_env.sh
```

## Slides preview

The claude.ai Slides artifact type previews a deck with Playwright loaded from the computer's own install, such as `/opt/node-tools/node_modules`, and Chromium from `CHROMIUM_PATH` or `/opt/pw-browsers`. Without them Claude skips the preview. Install Playwright at the path the type gives as an example and Chromium at the path it names, so that no setting has to point at them. The commands need Node and npm, and they have been tested on macOS only. The first two lines need `sudo`, so run them in your own terminal:

```bash
sudo mkdir -p /opt/node-tools /opt/pw-browsers
sudo chown "$USER" /opt/node-tools /opt/pw-browsers
npm install --prefix /opt/node-tools playwright
PLAYWRIGHT_BROWSERS_PATH=/opt/pw-browsers /opt/node-tools/node_modules/.bin/playwright install chromium
```

A Playwright update can need a newer Chromium build, so run the last line again after updating Playwright in `/opt/node-tools`.

## Knowledge bases

The rule `user/shared/rules/knowledge-bases.md` points Claude at two knowledge bases, an LLM wiki and a Zettelkasten, through environment variables, so this public repo holds no path to them. Set the ones this machine has in the shell profile that starts Claude Code, such as `~/.zshrc`. Claude skips a knowledge base whose variable is unset. An Obsidian vault synced through iCloud sits under `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/`.

```bash
export LLM_WIKI_DIR="<path to the LLM wiki repo>"
export ZETTELKASTEN_DIR="<path to the Zettelkasten vault>"
```

In auto mode, Claude Code asks once whether to allow reads outside the working directories. Answer with a "Yes" option. "No, and block reads outside the working directories from now on" sets `permissions.blockReadsOutsideWorkingDirectories`, and Claude can no longer read the knowledge bases from other projects.
