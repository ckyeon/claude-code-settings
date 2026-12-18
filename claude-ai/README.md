# claude.ai skills

Skills that run on claude.ai and keep their source here. They are declared: this repo holds each skill's source and the steps to upload it, and a person uploads it. claude.ai then syncs the skill back into Claude Code, where it is listed under "claude.ai sync". That is why `install.sh` does not link `claude-ai/skills/` into `~/.claude/skills`: a local link would show the same skill twice.

| Skill | Copies content from | Upload again when |
|---|---|---|
| `korean-review` | `SKILL.md` § "한국어 글쓰기 규칙" is a copy of `user/shared/rules/korean-writing.md`, trimmed for reviewing | its `SKILL.md` changes |

A copy does not follow its source. When `user/shared/rules/korean-writing.md` changes, make the same change in the skill's copy, then upload the skill again. `claude-ai/copies.json` declares the copy and where it differs from its source, as trimmed or reworded text, and `bin/check-integrity` fails when the copy no longer equals its source with those differences applied. To trim or reword more in a copy, add the difference there.

## Personal instructions

`instructions.md` is the whole text of the account-wide instructions claude.ai applies to every conversation. A person pastes it under Settings > Your Claude > Instructions ("Instructions for Claude" in the older Settings layout), replacing what is there, and pastes it again whenever the file changes. It has two parts:

- "STATUS.md" has claude.ai read a connected project's `STATUS.md` first and leave it to Claude Code (ADR 0176, ADR 0180).
- "한국어 글쓰기" is a copy of `user/shared/rules/korean-writing.md`, declared in `copies.json` like the `korean-review` copy. It leaves out the project glossary section, which points at a project's own files. It keeps the English and en-dash parts that `korean-review` drops, because claude.ai also writes English.

So a change to `korean-writing.md` means changing both copies, uploading `korean-review`, and pasting `instructions.md` again.

## Upload a skill

Zip the skill's folder, leaving out its `evals/`:

```bash
cd claude-ai/skills
zip -r ~/Downloads/korean-review.zip korean-review -x 'korean-review/evals/*'
```

Upload the zip in claude.ai under [Customize > Skills](https://claude.ai/customize/skills). The archive holds the skill folder at its root, the layout claude.ai expects.

The upload reaches this machine when the next Claude Code session starts. Claude Code syncs it as a plugin into `~/.claude/plugins/synced/<account>/<name>/`, and each later upload adds a generation beside it (`<name>~g2`, `<name>~g3`). Sessions that were already running keep the generation they started with. Older Claude Code versions synced into `~/.claude/skills/synced/` instead.

Once synced, `bin/check-machine` compares the newest generation with the source here, or the copy in the older layout when the plugin layout has no generation of the skill. A declared skill that has not synced is an error. A synced copy that differs is a warning to upload again. A newest generation without `SKILL.md` is a warning to check again after the next session starts.

## Test a skill

Each skill's `evals/` holds test cases in the layout `skill-creator` and `claude plugin eval` read: a prompt, input files, and one grader per expected finding.

Run the cases outside this repo. A subagent started from a session here sees the latest commit subjects and its own working path, and one run read the expected result from them (ADR 0154). ADR 0155 ran each case this way:

1. Copy the input file into a folder that is not inside a git repository. For a run with the skill, also copy its `SKILL.md` to `instructions/SKILL.md` in that folder. Name each folder with random characters, so the name says nothing about the configuration or the expected result, and keep the mapping from folder to configuration outside the folders.
2. In the prompt, point a run with the skill at `./instructions/SKILL.md`, and tell a run without it not to call the Skill tool. Leave out words such as "baseline".
3. Start each run with `claude -p` from inside its folder. The setting turns off claude.ai sync, so the skill's current description does not reach a run that should not have it:

   ```bash
   claude -p "<prompt>" --output-format stream-json --verbose --no-session-persistence \
     --strict-mcp-config --model <model> --allowedTools Read \
     --settings '{"syncClaudeAiSkills": false}'
   ```

   When starting it from a Claude Code session, first remove `CLAUDECODE`, `AI_AGENT`, and the `CLAUDE_*` variables from the environment, as `evals/run.py` does, and set `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1`.
4. Grade the final answers with the case's graders. When comparing configurations, give the grader each answer under a neutral label, so it does not know which configuration wrote it.
