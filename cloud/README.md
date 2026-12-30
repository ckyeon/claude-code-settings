# Cloud sessions

Cloud sessions, including a Claude Project's cloud threads, read nothing from your machine's `~/.claude/`. A cloud environment's setup script fills the gap. It is declared: this repo holds the script, and a person pastes it into claude.ai/code.

| File | What it does |
|---|---|
| `environment-setup.sh` | The text to paste. Clones this repo's `main` and runs `install.sh`. If either fails, it writes a `CLAUDE.md` that has Claude say so |
| `install.sh` | Copies `CLAUDE.md`, `rules/adr.md`, `rules/korean-writing.md`, and `rules/status-file.md` from `user/shared/` into `~/.claude/` |

Settings, hooks, plugins, and the other rule and skills are not copied (ADR 0196). claude.ai skills reach cloud sessions through account sync.

## Set up

1. On the new-session screen of [claude.ai/code](https://claude.ai/code), open the environment selector under the message box and add an environment. Keep network access at **Limited**, which allows GitHub.
2. Paste the whole of `environment-setup.sh` into **Setup script** and save.
3. Pick that environment for each session you start. For a Project, pick it once in **Project settings > Environment**. Threads already running keep the old one.

To check, ask a new session which files under `~/.claude/` its instructions came from.

## After a change

A change to the copied files needs a push and nothing else. The environment is cached for about two days, so a new session can start with the old files until then. A failed install is cached the same way. To apply a change or retry at once, edit any character of the setup script in the environment. Paste the script again only when `environment-setup.sh` itself changes.

## The Project coordinator

In the one test made, the Project coordinator did not see files the setup script wrote. Whether it had restarted after the environment was picked is unknown. A rule it needs goes in **Project settings > General > Project instructions**, which also reaches every new thread.
