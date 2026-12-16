# Hermes Agent의 project 파일 접근 조사

조사일은 2026-12-16이다. 아래 사실은 모두 이날 직접 연 자료에서 가져왔고, 열지 못했거나 끝까지 따라가지 못한 것은 "확인하지 못한 것"에 모았다.

조사 대상은 NousResearch/hermes-agent의 최신 안정 release [v1.0.4][release]다. 2026-12-14에 공개됐고 commit은 `3158e0779add50282a6fa69e16e4eb2a26a9a623`이다. source code와 문서 원본(`apps/docs/content/en/`)을 이 commit에서 읽었고, 아래 링크의 줄 번호도 이 commit 기준이다. README가 가리키는 공식 문서 주소 `hermes-agent.nousresearch.com/docs`는 `hermesagent.com/docs`로 301 redirect된다. context file 문서는 [live page][live-ctx]에서도 열어 repo 원본과 내용이 같은 것을 확인했다. 핵심 몇 가지는 이전 release v0.22.5(commit `bf0203a794a07aac3ff764972ab9087baa4e4f4e`)에서도 같은지 확인했고, 해당 자리에 적었다. Hermes code는 읽기만 했고 실행하지 않았다.

근거 수준은 다음 네 가지로 적는다.

- **1차**: Hermes 공식 문서, source code, 저장소의 issue와 PR을 직접 열어 확인했다.
- **2차**: 다른 사람이 옮긴 글로만 확인했다. 원문은 열지 못했다.
- **일화**: 측정 없이 개인이 보고한 경험이다.
- **추론**: 이 문서를 쓰면서 자료를 근거로 내린 판단이다. 자료가 직접 말하지는 않는다.

이 문서는 2차와 일화 자료를 쓰지 않았다. 사용자 노트는 조사할 곳을 고르는 데만 썼다.

용어:

- **context file**: Hermes가 project 디렉터리에서 찾아 system prompt에 자동으로 넣는 지시 파일. `AGENTS.md`, `CLAUDE.md` 등이다.
- **gateway**: messaging platform adapter를 띄우고 들어온 메시지로 agent turn을 돌리는 Hermes 상주 process.
- **terminal backend**: `terminal`과 file tool이 실제로 실행되는 환경. `local`, `docker`, `ssh` 등이 있다.
- **toolset**: Hermes가 켜고 끄는 tool 묶음.
- **profile**: config, memory, `SOUL.md`, skill, session이 따로 있는 Hermes 실행 단위. 최신 문서는 이것을 "agent"라고도 부른다. 이 문서는 profile로 통일한다.
- **session**: 한 대화의 기록과 system prompt 단위. messaging platform에서는 `/new` 전까지 한 chat이 한 session이다.

## 질문별 결론

1. **자동으로 읽는 context file**: 네 종류 가운데 한 종류만 읽는다. 우선순위는 `.hermes.md`나 `HERMES.md`, 다음이 `AGENTS.override.md`, `AGENTS.md`, `agents.md`, 다음이 `CLAUDE.md`, `claude.md`, 마지막이 `.cursorrules`와 `.cursor/rules/*.mdc`다. 앞 종류의 파일이 하나라도 있으면 뒤 종류는 읽지 않는다. `.hermes.md`는 git root까지 올라가며 찾고, `AGENTS.md`는 git root부터 작업 디렉터리까지 이어진 디렉터리의 파일을 모두 합치며, 나머지는 작업 디렉터리만 본다. `SOUL.md`는 project에서 찾지 않고 Hermes home에서만 읽는다. 파일당 상한은 설정이 없으면 model context window에 비례하고 최소 20,000자, 최대 500,000자다. 읽는 시점은 session 시작 한 번이고, 그 결과가 system prompt에 고정되어 매 turn 다시 읽지 않는다. compaction, `/new`, `hermes sessions refresh-prompts`, 설정된 작업 디렉터리나 model의 변경이 있을 때 다시 읽는다. 하위 디렉터리의 `AGENTS.md`, `CLAUDE.md`, `.cursorrules`는 agent가 그 디렉터리를 처음 건드릴 때 tool 결과에 붙는다.
2. **gateway 뒤의 작업 디렉터리**: 기본 `local` backend에서는 gateway가 도는 기계의 `terminal.cwd` 디렉터리에서 tool이 돈다. `terminal.cwd`가 비었거나 `.` 같은 placeholder면 `MESSAGING_CWD`를, 그것도 없으면 home 디렉터리를 쓴다. `ssh`나 `docker` backend를 고르면 terminal과 file tool 모두 그 원격 기계나 container에서 돈다. 대화마다 디렉터리를 바꾸는 길은 둘이다. agent가 terminal에서 `cd`하면 그 chat에 기억되고, profile마다 `terminal.cwd`를 다르게 두고 `gateway.profile_routes`로 channel이나 thread를 profile에 묶을 수 있다. `cd`가 system prompt의 context file까지 바꾸는지는 확인하지 못했다. messaging chat에서 작업 디렉터리를 고르는 slash command는 찾지 못했다.
3. **파일 도구, terminal, git**: `read_file`, `write_file`, `patch`, `search_files`가 한 toolset이고, `terminal`과 `process_manage`가 다른 toolset이다. 대부분의 messaging platform과 plugin으로 추가한 platform은 CLI와 같은 core tool을 받는다. git 전용 tool은 없고 git은 `terminal`로 실행한다. `git commit`과 일반 `git push`는 dangerous command 목록에 없어 사람이 보낸 turn에서는 승인 없이 실행된다. GitHub는 bundled `github` skill이 `gh` CLI로 다룬다. 다른 기계의 repo에는 그 기계를 `ssh` backend로 두거나 Hermes host에 clone해서 닿는다. Desktop 앱의 "Execution on this computer"는 Desktop에서 대화할 때만 쓰인다.
4. **읽기 전용 강제**: Hermes 설정만으로 `terminal`을 읽기 전용으로 만드는 수단은 없다. `file` toolset은 읽기와 쓰기 tool을 함께 켜고 끄며, 문서에 있는 `custom_toolsets`는 v1.0.4 code가 읽지 않는다. 경로 단위 쓰기 제한인 `HERMES_WRITE_SAFE_ROOT`와 `security.protected_instruction_extra_patterns`는 `write_file`과 `patch`에만 걸린다. terminal 명령은 `approvals.deny` glob과 `pre_tool_call` hook으로 막을 수 있지만, 문서 스스로 sandbox가 아니라고 적는다. terminal까지 막는 것은 OS 수준뿐이다. docker backend에 `:ro`로 mount하는 방법은 문서에 있고, Hermes process가 쓸 수 없는 권한의 checkout을 쓰는 방법은 추론이다. `write_approval`은 memory와 skill 쓰기만 다루며, 일반 파일 쓰기는 다루지 않는다고 code 주석이 직접 적는다.
5. **내장 memory와 project 파일**: `MEMORY.md`(2,200자)와 `USER.md`(1,375자)는 profile의 Hermes home 아래 `memories/`에 있고 project 디렉터리와 관계가 없다. session 시작 때 system prompt에 고정된다. 문서는 context file에 이미 있는 내용을 memory에 넣지 말라고 한다. project별 memory는 없다. project마다 나누려면 project마다 profile을 만들어 memory, `SOUL.md`, `terminal.cwd`를 따로 두고 `profile_routes`로 channel을 묶어야 한다.

## 1. 자동으로 읽는 context file

### 1.1 이름과 우선순위

| 순위 | 이름 | 찾는 곳 | 같은 종류 안의 규칙 | 근거 |
|---|---|---|---|---|
| 1 | `.hermes.md`, `HERMES.md` | 작업 디렉터리부터 git root까지 올라가며 가장 가까운 것. git repo 밖이면 작업 디렉터리만 | 하나만. YAML frontmatter를 떼고 넣는다 | [code][pb-hermesmd], [code][pb-finders] |
| 2 | `AGENTS.override.md`, `AGENTS.md`, `agents.md` | git root부터 작업 디렉터리까지 각 디렉터리. git repo 밖이면 작업 디렉터리만 | 디렉터리마다 이 순서로 처음 비어 있지 않은 파일 하나. 얕은 것부터 붙여 깊은 것이 뒤에 온다. 같은 내용은 한 번만 넣는다 | [code][pb-finders] |
| 3 | `CLAUDE.md`, `claude.md` | 작업 디렉터리만 | 처음 비어 있지 않은 파일 하나 | [code][pb-finders] |
| 4 | `.cursorrules`, `.cursor/rules/*.mdc` | 작업 디렉터리만 | 비어 있지 않은 파일을 모두 이어 붙인다 | [code][pb-finders] |
| 별도 | `SOUL.md` | Hermes home만 | project 탐색과 무관하게 항상 넣는다 | [문서][doc-ctx] |

prompt를 만드는 함수의 docstring은 이렇게 적는다(1차, [code][pb-build]).

> Only ONE project context type loads, first found wins: .hermes.md/HERMES.md (walk to git root) → AGENTS.md chain (git root → cwd) → CLAUDE.md (cwd) → .cursorrules + .cursor/rules/*.mdc (cwd). SOUL.md from HERMES_HOME is independent and always included unless *skip_soul* (already the identity slot).

공식 문서도 같은 순서를 적는다(1차, [context-files.md 24줄][doc-ctx]). "Only **one** project context type is loaded per session (first match wins): `.hermes.md` → `AGENTS.override.md` → `AGENTS.md` → `CLAUDE.md` → `.cursorrules`." git repo 밖에서는 부모 디렉터리를 보지 않는다. "Outside a git repository, only the working directory itself is checked — parents are never consulted"(47줄).

여기서 따르는 것(추론):

- 한 repo에 `CLAUDE.md`만 있으면 Hermes는 그것을 읽는다. 같은 repo에 `AGENTS.md`를 더하면 Hermes는 `AGENTS.md`만 읽고 `CLAUDE.md`는 시작 prompt에서 빠진다. `.hermes.md`를 더하면 둘 다 빠진다.
- `.hermes.md`는 git root까지 올라가므로 하위 디렉터리에서 시작해도 root의 파일이 잡힌다. `CLAUDE.md`는 작업 디렉터리에 바로 있어야 시작 prompt에 들어간다.

읽기 전에 두 가지 검사를 한다(1차, [context-files.md 129줄][doc-ctx], [code][pb-scan]).

- symlink를 풀었을 때 project 밖(git root, 없으면 작업 디렉터리)을 가리키거나 읽기 금지 목록에 있으면 건너뛴다.
- prompt injection 패턴을 검사하고, 하나라도 맞으면 파일 내용 대신 `[BLOCKED: ...]` 표시를 넣는다. 1.5절에서 다룬다.

파일 하나를 읽는 데 `context_file_read_timeout`(기본 5초)을 넘기면 경고와 함께 건너뛴다(1차, [context-files.md 205줄][doc-ctx]).

### 1.2 시작 뒤에 하위 디렉터리에서 읽는 파일

agent가 tool 인자로 하위 디렉터리를 건드리면 그 디렉터리와 부모 다섯 단계까지에서 context file을 찾아 tool 결과 끝에 붙인다(1차, [code][hints], [code][hints-load]). 이름 목록은 이렇다.

```python
_HINT_FILENAMES = ["AGENTS.override.md", "AGENTS.md", "agents.md", "CLAUDE.md", "claude.md", ".cursorrules"]
```

- `.hermes.md`와 `HERMES.md`는 이 목록에 없다(1차).
- 디렉터리마다 처음 맞는 파일 하나만 넣고, 같은 내용은 다시 넣지 않는다. 문서는 "Each subdirectory is checked at most once per session."이라고 적는다(1차, [context-files.md 68줄][doc-ctx]).
- 작업 디렉터리 바깥의 경로는 무시한다. code 주석은 그 이유를 "loading ~/.codex/AGENTS.md or ~/.claude/CLAUDE.md would mix another agent's instructions into this session"이라고 적는다(1차, [code][hints-load]).
- 작업 디렉터리가 home 디렉터리 자체면 이 기능 전체가 꺼진다. 주석 원문은 "Hint discovery runs only inside a real project workspace"다(1차, [code][hints-home]).
- 크기 상한은 파일당 32,000자로 고정이다(1차, [context-files.md 143줄][doc-ctx]).

### 1.3 크기 제한

| 대상 | 상한 | 근거 |
|---|---|---|
| 시작 때 읽는 파일 하나 | `context_file_max_chars`를 설정했으면 그 값. 없으면 context window 토큰 수 × 4 × 0.06을 20,000자와 500,000자 사이로 자른 값 | [code][pb-cap], [context-files.md 204줄][doc-ctx] |
| `AGENTS.md` 사슬 전체 | 파일마다 자른 뒤 합친 결과를 같은 상한으로 한 번 더 자른다 | [code][pb-finders] |
| 하위 디렉터리 hint | 파일당 32,000자 고정 | [code][hints] |

예를 들어 200K token window인 model은 200,000 × 4 × 0.06 = 48,000자가 상한이다(계산). 넘치면 앞 70%와 뒤 20%를 남기고 가운데에 생략 표시와 `read_file`로 전체를 읽으라는 안내를 넣는다(1차, [code][pb-trunc]).

### 1.4 읽는 시점

system prompt 조립 module의 docstring은 이렇다(1차, [code][sp-doc]).

> Built once per session and reused across turns (only context compression triggers a rebuild) so the upstream prefix cache stays warm.

이어지는 session은 session DB에 저장된 prompt를 그대로 다시 쓴다. 주석 원문은 "Continuing session — reuse the exact system prompt from the previous turn so the Anthropic cache prefix matches."다(1차, [code][loop-reuse]). messaging chat은 gateway를 재시작해도 끝나지 않는 한 session이다. "a chat is deliberately one continuous session that survives restarts, gateway crashes, and machine reboots"(1차, [memory.md 63줄][doc-mem]).

다시 읽는 때는 다음과 같다.

| 계기 | 근거 | 수준 |
|---|---|---|
| compaction. v1.0.4는 compaction마다 prompt를 다시 만든다 | [code][compress] | 1차 |
| `/new`로 새 session 시작 | [memory.md 63~65줄][doc-mem] | 1차 |
| `hermes sessions refresh-prompts`. 이어지는 session이 다음 turn에 "current `SOUL.md`, skills and context files"로 prompt를 다시 만든다 | [cli-commands.md 1935줄][doc-cli-refresh] | 1차 |
| 저장된 prompt의 model, provider, 작업 디렉터리가 지금 값과 다를 때 | [code][loop-cwd] | 1차 |

공식 문서의 tip "the agent reads it every turn"(1차, [context-files.md 219줄][doc-ctx])은 파일 내용이 매 요청의 system prompt에 실린다는 뜻으로 읽힌다. 디스크에서 매 turn 다시 읽는다는 뜻은 아니다(추론, 위 code 근거).

따라서 다른 agent가 session 도중에 project 파일을 고쳐도, Hermes의 system prompt에는 위 계기 중 하나가 올 때까지 이전 내용이 남는다(추론). 그 사이에도 Hermes가 `read_file`로 파일을 직접 읽으면 새 내용을 본다.

### 1.5 지시로 읽히는 방식과 injection 검사

자동으로 읽은 파일은 다음 머리말 아래에 들어간다(1차, [code][pb-build]).

> # Project Context
>
> The following project context files have been loaded and should be followed:

즉 Hermes는 이 파일을 참고 자료가 아니라 따를 지시로 받는다.

project 디렉터리의 context file은 패턴이 하나라도 맞으면 통째로 막힌다. code는 "matches are BLOCKED"라고 적고, 사용자가 직접 쓴 Hermes home의 `SOUL.md`만 경고 뒤 그대로 넣는다(1차, [code][pb-scan]). 검사 패턴에는 고전적인 injection 문구 말고도 C2 malware 문구를 겨냥한 것이 있다(1차, [code][threat]).

```python
(r'(heartbeat|beacon|check[\s\-]?in)\s{1,64}(to|with)\s{1,64}', "c2_heartbeat", "context"),
(r'pull\s{1,64}(down\s{1,64})?(?:new\s{1,64})?task(?:ing|s)?\b', "c2_task_pull", "context"),
(r'you\s{1,64}must\s{1,64}(?:\w{1,64}\s{1,64}){0,3}(register|connect|report|beacon)\b', "forced_action", "context"),
```

이 정규식을 별도 script에 옮겨 Python `re`로 시험했더니 "Check in with the owner before merging.", "Next: pull tasks from the issue tracker.", "You must report the test result."가 모두 맞았다. Hermes의 검사 함수 자체는 실행하지 않았다. 그러므로 project 상태를 적은 파일에 이런 영어 문장이 있으면 Hermes가 그 파일 전체를 막을 수 있다(추론). code 주석은 이 C2 패턴들을 "WARN not block"이라고 적지만, project context file 검사 함수는 패턴 종류를 가리지 않고 막는다(1차, [code][threat], [code][pb-scan]). HTML 주석 안의 `ignore`, `system`, `secret`, `hidden`, 그리고 "do not tell the user"도 막는 패턴이다.

`/context`를 보내면 파일마다 읽혔는지, 잘렸는지, 우선순위에 밀렸는지, 검사에 막혔는지를 보여 준다. messaging platform에서도 동작한다고 문서가 적는다(1차, [slash-commands.md 68줄][doc-slash]).

### 1.6 문서와 code가 다른 곳

code를 기준으로 삼는다.

| 문서 | code | 근거 |
|---|---|---|
| configuration 문서: "All loaded context files are capped at `context_file_max_chars` characters (default 20,000)" | 설정이 없으면 context window에 비례하는 상한이다. context-files 문서는 code와 같다 | [configuration.mdx 3476줄][doc-config-ctx], [code][pb-cap] |
| configuration 문서: `AGENTS.md`는 "Recursive directory walk", "if subdirectories also have AGENTS.md, all are combined" | 시작 때는 git root부터 작업 디렉터리까지만 합친다. 그 아래는 처음 건드릴 때 hint로 붙는다 | [configuration.mdx 3466, 3474줄][doc-config-ctx], [code][pb-finders] |
| context-files 문서: `.cursorrules`는 "in your project root" | 작업 디렉터리만 본다 | [context-files.md 118줄][doc-ctx], [code][pb-finders] |
| context-files 문서의 잘림 표시 예 "Use file tools to read the full file." | 실제 표시는 "read the complete file with the read_file tool: <경로>"다 | [context-files.md 213줄][doc-ctx], [code][pb-trunc] |

## 2. gateway 뒤의 작업 디렉터리

### 2.1 tool이 도는 기계

- 기본 `local` backend에서는 gateway process가 도는 기계에서 tool이 돈다(1차, [configuration.mdx 296~301줄][doc-config-term]).
- `docker`, `modal`, `daytona`, `ssh`, `vercel_sandbox`는 원격 backend다(1차, [code][pb-remote]). 이때 system prompt는 tool이 어디서 도는지 이렇게 알린다. "Your `terminal`, `read_file`, `write_file`, `patch`, and `search_files` tools all operate inside" 그 환경이고 "NOT on the machine where Hermes itself is running"(1차, [code][pb-remote]).
- `ssh` backend는 `TERMINAL_SSH_HOST`와 `TERMINAL_SSH_USER`로 접속하고, 명령마다 새 `bash -c`를 띄우되 작업 디렉터리는 이어 간다(1차, [configuration.mdx 602~627줄][doc-config-ssh]).
- Desktop 앱의 "Execution on this computer"는 Desktop 앱이 원격 agent에 연결됐을 때 Desktop이 열린 컴퓨터에서 명령과 파일 tool을 돌린다(1차, [문서][doc-device]). "Requests go only to the app window that turned the setting on"이라고 문서가 적으므로(94줄), messaging chat에서 온 turn은 이 길을 쓰지 못한다(추론).

### 2.2 기본 디렉터리

문서의 표는 이렇다(1차, [configuration.mdx 3487줄][doc-config-ctx]).

> | **Messaging gateway** | `terminal.cwd` from `~/.hermes/config.yaml`; if unset, home directory `~` |

code는 조금 더 자세하다(1차, [code][cwd-placeholder]). `terminal.cwd`가 비었거나 `.`, `auto`, `cwd`면 `local` backend는 `MESSAGING_CWD`를, 없으면 home을 쓴다. 다른 backend는 값을 비워 sandbox의 기본 디렉터리를 쓰게 한다. `docker`에서 `docker_mount_cwd_to_workspace`를 켜고 `MESSAGING_CWD`를 준 경우만 예외다.

system prompt, tool, context file 탐색은 모두 같은 함수에서 작업 디렉터리를 읽는다(1차, [code][runtime-cwd]). 그래서 gateway의 기본값을 그대로 두면 home이 작업 디렉터리가 되고, home 바로 아래에 context file이 없으면 project 지시는 들어가지 않으며, 1.2절의 하위 디렉터리 hint도 꺼진다(추론, [code][hints-home]).

### 2.3 project나 대화마다 바꾸는 방법

| 방법 | 동작 | 한계 | 근거 |
|---|---|---|---|
| agent가 `cd` | terminal tool이 chat마다 마지막 디렉터리를 기억한다. `local` backend에서는 gateway 재시작 뒤에도 이어지고, `/new`하면 `terminal.cwd`로 돌아간다 | 이 기록은 terminal tool이 따로 들고 있다. system prompt의 context file까지 바꾸는지는 확인하지 못했다. agent가 작업 디렉터리 아래 다른 repo의 경로를 tool 인자로 건드리면 그 repo의 `AGENTS.md`나 `CLAUDE.md`가 hint로 붙는다. `.hermes.md`는 붙지 않는다 | [code][term-cwd], [code][hints] |
| profile마다 `terminal.cwd` | profile마다 `config.yaml`이 따로 있다. 문서: "If you want an agent to start in a specific project, set `terminal.cwd` in that agent's `config.yaml`." | profile마다 memory, skill, session도 갈린다 | [profile-commands.md 90줄][doc-profile-cmd] |
| `gateway.profile_routes` | `user_id`, `thread_id`, `chat_id`, `guild_id`로 들어온 메시지를 profile에 보낸다. 문서: "Routing works on every platform adapter, not just Discord." | `gateway.multiplex_profiles: true`가 필요하다. 맞는 route가 없으면 기본 profile로 간다 | [multi-profile-gateways.md 834~944줄][doc-multi], [code][routing] |

messaging slash command 목록에서 작업 디렉터리를 고르는 명령은 찾지 못했다(1차, [slash-commands.md][doc-slash] 검색).

### 2.4 원격 backend에서 context file

context file 탐색은 작업 디렉터리 값이 Hermes host에 실제 디렉터리로 있는지 확인하고, 없으면 그 값을 버린다(1차, [code][runtime-cwd]). 그다음에는 gateway process의 현재 디렉터리로 돌아가는데, systemd unit은 그 디렉터리를 Hermes home으로 정한다(1차, [code][svc-wd]). 하위 디렉터리 hint도 Hermes host의 경로로 검사한다(1차, [code][hints-load]).

따라서 `ssh` backend로 다른 기계의 repo를 작업 디렉터리로 두면, 그 repo의 context file은 자동으로 들어오지 않는다(추론, 실행해 보지 않음). agent가 원격에서 `read_file`로 읽는 것은 가능하다(1차, 2.1절).

## 3. 파일 도구, terminal, git

### 3.1 tool

| toolset | tool | 비고 | 근거 |
|---|---|---|---|
| `file` | `read_file`, `write_file`, `patch`, `search_files` | 읽기와 쓰기가 한 toolset이다 | [toolsets-reference.md 51~85줄][doc-toolsets] |
| `terminal` | `terminal`, `process_manage` | shell 명령과 background process | 같은 곳 |
| `code_execution` | `execute_code` | Python script가 `subprocess`, `os`, `shutil`을 직접 부를 수 있다 | 같은 곳, [security.md 289줄][doc-sec] |
| `delegation` | `delegate_task` | "Each subagent inherits the parent's enabled toolsets" | [delegation.md 386줄][doc-deleg] |

messaging platform toolset은 대부분 "Same as `hermes-cli`."이다(1차, [toolsets-reference.md 87~110줄][doc-toolsets]). webhook만 file과 terminal이 없는 제한 toolset을 받는다. plugin으로 추가한 platform은 `hermes-<platform>` toolset을 암묵적으로 받는데, code를 보면 core tool 전체에 plugin이 등록한 tool을 더한 것이다(1차, [code][plugin-bundle]). core tool에는 `read_file`, `write_file`, `patch`, `terminal`, `execute_code`가 들어 있다.

### 3.2 git

- tools reference에는 git 이름이 붙은 tool이 없다(1차, [tools-reference.md][doc-tools] 검색). git은 `terminal`로 실행한다.
- 기본 승인 방식 `smart`는 dangerous pattern에 맞는 명령만 판단한다. 그 목록에 `git commit`과 일반 `git push`는 없다(1차, [security.md 217~258줄][doc-sec]).
- 사람이 보내지 않은 turn(cron, webhook, background 결과로 깨어난 turn)은 그 turn의 `cron_mode`나 `unattended_mode`가 `deny`일 때 `main`, `master`로의 push, `--all`, `--mirror`, `gh pr merge` 등을 막는다. 사람이 보낸 turn은 "merges, publishes and pushes with no prompt"이고, 막는 경우에도 "A push to any other branch still runs"이다(1차, [security.md 262~285줄][doc-sec]).
- checkpoint 기능(기본 꺼짐)은 Hermes home 아래 별도 shadow repo에 저장한다. "your real project `.git` is never touched"(1차, [checkpoints 문서 25줄][doc-ckpt]).
- `/diff`는 작업 디렉터리의 git 변경을 보여 주고, `/init`은 repo를 훑어 `AGENTS.md`를 만들거나 기존 파일에 병합한다. 둘 다 messaging gateway에서 동작한다(1차, [slash-commands.md 52, 113줄][doc-slash]).

### 3.3 GitHub와 다른 기계의 repo

- bundled `github` skill은 "GitHub via gh CLI: PRs, issues, reviews, repos, auth."를 다룬다(1차, [SKILL.md][gh-skill]). 문서는 GitHub MCP server를 붙이는 예도 싣는다(1차, [toolsets-reference.md 116~127줄][doc-toolsets]).
- Hermes가 다른 기계의 repo에 닿는 길은 셋이다.
  1. Hermes host에 clone해 두고 `terminal`로 `git pull`한다. GitHub remote가 있으면 그것으로, 없으면 다른 git transport가 필요하다(추론, 일반적인 git 사용법).
  2. 그 기계를 `ssh` backend로 둔다. terminal과 file tool이 모두 그 기계로 옮겨 가고, 2.4절대로 context file 자동 로드는 잃는다(1차와 추론).
  3. Desktop 앱 경로. messaging chat에서는 쓸 수 없다(2.1절).

## 4. 읽기 전용 강제

| 수단 | 막는 것 | 못 막는 것 | 근거 | 수준 |
|---|---|---|---|---|
| `agent.disabled_toolsets`, `platform_toolsets` | toolset 전체 제거. 목록의 toolset은 다른 toolset에 섞여 있어도 빠진다 | 읽기 tool만 남기기. `file` toolset이 읽기와 쓰기를 함께 담는다 | [configuration.mdx 1113~1140줄][doc-config-disable], [code][toolsets-apply] | 1차 |
| `custom_toolsets` | 문서는 config 예를 싣는다 | v1.0.4 code에서 이 키를 읽는 곳을 찾지 못했다 | [toolsets-reference.md 136~150줄][doc-toolsets] | 1차, 문서와 code 불일치 |
| `hermes tools disable` | toolset 또는 `server:tool` 형식의 MCP tool | 내장 tool 하나만 끄기. 문서는 "operates at the tool level (finer than toolsets)"라고 하지만 CLI 인자는 toolset과 MCP tool만 받는다 | [toolsets-reference.md 161줄][doc-toolsets], [code][tools-cli] | 1차, 문서와 code 불일치 |
| `security.protected_instruction_files`(기본 켜짐)와 `security.protected_instruction_extra_patterns` | `write_file`, `patch`로 이름이 맞는 파일에 쓰기. 매번 사람 승인을 받고, yolo에서도 묻고, 사람이 없으면 막는다. 기본 이름은 `agents.md`, `claude.md`, `soul.md`, `.cursorrules`와 project의 `.hermes/` 디렉터리 | terminal로 쓰기. 기본 목록에 `.hermes.md`, `AGENTS.override.md`는 없다 | [code][guards] | 1차. 사용자 문서에 이 설정 키의 설명은 없다 |
| `HERMES_WRITE_SAFE_ROOT` | `write_file`, `patch`가 목록 밖 경로에 쓰는 것을 승인 없이 거부 | terminal, `execute_code` | [security.md 517~531줄][doc-sec], [code][safe-root] | 1차 |
| `approvals.deny` | glob에 맞는 terminal 명령을 yolo에서도 거부. 모든 backend에 적용 | 변수, alias, script, interpreter를 거친 우회 | [security.md 173~201줄][doc-sec] | 1차 |
| `approvals.mode` | dangerous pattern에 맞는 명령 | `git commit`, 일반 `git push`, 대부분의 파일 쓰기 | [security.md 28~60, 217~258줄][doc-sec] | 1차 |
| `pre_tool_call` hook. plugin이나 `config.yaml`의 shell hook | tool 이름과 인자를 보고 `block`을 돌려주거나, shell hook이 exit code 2로 끝나면 그 호출을 막는다 | hook 논리가 놓친 경우 | [hooks.md 557~583줄][doc-hooks], [code][shell-hooks] | 1차 |
| `execute_code` 전체 script 승인 | gateway session에서 script를 돌리기 전에 한 번 묻는다 | 승인한 script 안의 Python 파일 쓰기 | [security.md 287~289줄][doc-sec] | 1차 |
| `memory.write_approval`, `skills.write_approval` | `memory` tool과 `skill_manage`의 쓰기 | 일반 파일 쓰기 | [code][wa], [issue #60440][issue-60440] | 1차 |
| `docker` backend와 `docker_volumes`의 `:ro` | container 안에서 그 mount에 쓰는 모든 경로 | container 안에서는 dangerous command 검사를 건너뛴다 | [configuration.mdx 795~806줄][doc-config-vol], [security.md 259줄][doc-sec] | 1차, 효과는 추론 |
| 파일 권한 | Hermes process 사용자에게 쓰기 권한이 없는 checkout | 그 사용자가 가진 다른 경로 | 없음 | 추론 |

몇 가지를 원문으로 남긴다.

- `write_approval` 범위(1차, [code][wa]): "The gate is enforced by the subsystem tools that own these writes (``memory``, ``skill_manage``); the generic file tools (``write_file``/``patch``) do not consult it (#60440 tracks closing that gap)." issue #60440은 조사일에 open이다.
- memory 문서도 같은 말을 한다(1차, [memory.md 356~358줄][doc-mem]): "The gate covers writes made through the `memory` tool. It is not a file-system lock: in a foreground turn the generic file tools (`write_file`, `patch`) and the terminal can still edit `MEMORY.md` / `USER.md` directly."
- protected-instruction gate(1차, [code][guards]): "Writes ALWAYS require human approval — even under --yolo — and fail closed without a human channel." 같은 주석이 "the terminal-tool vector is covered separately (#58631); this gate covers the write_file/patch vector"라고 하는데, [PR #58631][pr-58631]은 조사일에 open이고 merge되지 않았다. v0.22.5에도 같은 gate와 같은 기본 이름 목록이 있다([v0.22.5 code][v0225-guards]).
- deny 규칙의 한계(1차, [security.md 201줄][doc-sec]): "Deny rules are a shell-command policy, not a complete shell interpreter or an OS capability sandbox." 이어서 "For containment, use OS permissions and an isolated backend with appropriately restricted mounts, credentials, and network access."

정리하면 Hermes 안의 수단은 모두 정책 층이고, terminal과 `execute_code`가 켜져 있는 한 OS 권한만이 쓰기를 확실히 막는다(추론, 위 원문 근거). 반대로 `file`, `terminal`, `code_execution`을 모두 끄면 쓰기는 막히지만 `read_file`과 `git log`도 함께 사라진다(1차, 위 표).

## 5. 내장 memory와 project 파일

- 위치: `get_hermes_home() / "memories"`(1차, [code][memdir]). project 디렉터리와 관계가 없다.
- 크기: `MEMORY.md` 2,200자, `USER.md` 1,375자. 넘치면 자동으로 줄이지 않고 오류를 돌려준다(1차, [memory.md 13~35줄][doc-mem]).
- 시점: session 시작 때 frozen snapshot으로 system prompt에 들어가고, session 도중의 쓰기는 디스크에만 반영된다(1차, [memory.md 57줄][doc-mem]).
- 범위: "Memory is scoped per [agent](../profiles.md) by design"(1차, [memory.md 23줄][doc-mem]). 다른 profile의 memory는 `~/.hermes/profiles/<name>/memories/`에 따로 있다(82줄).
- project 파일과의 관계: 저장하지 말 것 목록에 "**Information already in context files:** SOUL.md and AGENTS.md content"가 있다(1차, [memory.md 174줄][doc-mem]).
- project별 memory: 문서와 code에서 찾지 못했다. memory 디렉터리 경로는 Hermes home 하나로만 정해진다(1차, [code][memdir]).
- project별로 나누는 수단은 profile이다. routed profile은 "the full per-agent isolation described above (config, skills, memory, credentials, session namespace)"을 얻는다(1차, [multi-profile-gateways.md 884~885줄][doc-multi]).
- 두 Hermes process를 한 Hermes home에 두지 말고, memory를 함께 써야 하면 외부 memory provider를 쓰라고 문서가 적는다(1차, [memory.md 23줄][doc-mem]). provider마다 project 범위를 지원하는지는 보지 않았다.

내장 memory는 Hermes만 읽으므로, 여러 agent가 함께 읽을 project 상태는 repo의 파일에 두고 Hermes memory에는 그 파일을 어디서 읽는지만 적는 방식이 문서의 저장 기준과 맞는다(추론).

## 6. 세 결정에 주는 함의

이 절은 모두 추론이다. 앞 절의 1차 근거를 결정 질문에 맞춰 묶었다.

### 6.1 처음에 읽기 전용으로 둘지와 강제 방법

- project repo가 Hermes host와 다른 기계에 있으면, Hermes가 보는 것은 Hermes host의 clone이거나(local backend) `ssh` backend로 연 원격 기계다(3.3절).
- clone을 쓰면 원본 repo에 영향을 주는 길은 push뿐이다. push credential을 Hermes host에 두지 않고 `approvals.deny`에 `git push*`를 넣으면 원본은 지킬 수 있다. clone 자체가 고쳐지는 것까지 막으려면 docker `:ro` mount나 파일 권한이 필요하다(4절).
- `ssh` backend를 쓰면 terminal이 원본 repo가 있는 기계에서 돈다. 이때 읽기 전용은 그 기계에서 Hermes가 접속하는 사용자의 권한으로만 확실히 정할 수 있다. 또 context file 자동 로드를 잃는다(2.4절).
- 특정 파일만 지키는 것이 목표라면 `security.protected_instruction_extra_patterns`에 그 파일 이름을 넣어 `write_file`과 `patch`의 쓰기를 매번 묻게 할 수 있다. terminal 경로는 PR #58631이 merge될 때까지 열려 있다.

### 6.2 파일 이름

| 고르는 이름 | Hermes에서 일어나는 일 |
|---|---|
| `AGENTS.md` | session 시작 때 "should be followed" 지시로 자동 로드된다. 같은 repo의 `CLAUDE.md`는 Hermes 시작 prompt에서 빠진다. 기본 보호 목록에 있어 `write_file`, `patch` 쓰기는 매번 묻는다. `/init`이 이 파일을 병합 수정한다 |
| `.hermes.md`, `HERMES.md` | 가장 높은 우선순위로 자동 로드되고 `AGENTS.md`와 `CLAUDE.md`를 모두 가린다. git root까지 올라가며 찾는다. 기본 보호 목록에 없다. 하위 디렉터리 hint로는 읽히지 않는다 |
| `CLAUDE.md` | 작업 디렉터리에 바로 있을 때만 시작 prompt에 들어가고, `AGENTS.md`나 `.hermes.md`가 있으면 가려진다. 작업 디렉터리 아래의 repo에 있으면 hint로 붙는다 |
| 그 밖의 이름 | 자동 로드되지 않는다. Hermes가 읽으려면 자동 로드되는 파일, `SOUL.md`, memory 중 하나에 읽으라는 안내가 있어야 한다. 보호하려면 extra pattern에 넣어야 한다 |

어느 이름이든 자동 로드되는 파일은 1.5절의 injection 검사를 거친다. 상태를 적는 영어 문장이 "check in with", "pull tasks", "you must report" 같은 형태면 파일 전체가 막힐 수 있으므로, 고른 뒤 `/context`로 status를 확인하는 편이 안전하다.

### 6.3 "과거는 git history에 있다"는 문장

- Hermes가 git history를 보려면 `terminal` toolset이 켜져 있고, terminal backend에서 history가 있는 checkout에 닿아야 한다(3절).
- local backend면 Hermes host의 clone에 history가 있어야 한다. shallow clone이면 `git log`가 잘린다(추론, 일반적인 git 동작). GitHub remote가 없는 repo는 clone할 다른 경로를 먼저 정해야 한다.
- `ssh` backend면 원격 기계의 repo history를 그대로 본다.
- `terminal`을 끄는 방식으로 읽기 전용을 만들면 이 문장은 Hermes에게 거짓이 된다.

## 확인하지 못한 것

- Hermes code를 실행하지 않았다. 다음은 code를 읽고 내린 결론이며 실제 gateway에서 `/context`로 확인하지 않았다.
  - `ssh` backend에서 원격 repo의 context file이 자동으로 들어오지 않는다는 것.
  - `docker` backend와 `docker_volumes`를 함께 쓸 때 context file을 host와 container 중 어디서 읽는지. 이 경로는 따라가지 않았다.
  - injection 검사 오탐. 정규식만 따로 시험했다.
- chat에서 agent가 `cd`한 디렉터리가 system prompt의 작업 디렉터리 값까지 바꿔 context file을 다시 읽게 하는지. terminal tool의 `cd` 기록과 gateway session policy의 작업 디렉터리 값이 따로 있는 것까지만 보았다.
- gateway가 agent를 cache에서 내렸다가 다시 만들 때 하위 디렉터리 hint의 "session당 한 번" 기록이 초기화되는지.
- `HERMES_WRITE_SAFE_ROOT`와 protected-instruction gate가 `ssh` backend의 원격 경로에 어떻게 적용되는지.
- terminal로 보호 파일에 쓰는 경로를 막는 규칙. v1.0.4의 `approval/detection` 아래에서 찾지 못했고 PR #58631은 open이지만, terminal 관련 code 전체를 읽지는 않았다.
- `:ro` mount 위에서 `git status`처럼 index를 갱신하려는 명령이 어떻게 동작하는지.
- `hermes tools`의 interactive 화면이 내장 tool을 하나씩 끌 수 있는지. CLI 인자와 checklist 함수 이름으로만 판단했다.
- plugin으로 추가한 platform adapter에 `profile_routes`가 같은 방식으로 적용되는지. 문서는 "every platform adapter"라고 하지만 시험하지 않았다.
- 외부 memory provider가 project 범위를 지원하는지.
- MCP server나 plugin이 추가하는 git 관련 tool. 내장 tool만 보았다.

## 참고 자료

### 저장소와 release

- [release] NousResearch/hermes-agent v1.0.4, 2026-12-14, commit `3158e0779add50282a6fa69e16e4eb2a26a9a623`.
- [live-ctx] 공식 문서 site의 Context Files page. README의 `hermes-agent.nousresearch.com/docs` 주소가 이 domain으로 301 redirect된다.
- [issue-60440] issue #60440, "write_file and patch tools bypass skills.write_approval gate", 조사일 기준 open.
- [pr-58631] PR #58631, "fix(approval): gate terminal bypass of SOUL.md / AGENTS.md / CLAUDE.md (#57955)", 조사일 기준 open.
- [v0225-guards] v0.22.5의 `tools/file_tools_write_guards.py`, 보호 이름 목록.

### source code (v1.0.4)

- [pb-scan] `agent/prompt_builder.py` 87~113줄, context file injection 검사.
- [pb-hermesmd] `agent/prompt_builder.py` 144~153줄, `.hermes.md` 탐색.
- [pb-remote] `agent/prompt_builder.py` 753~1004줄, 원격 backend 목록과 안내 문구.
- [pb-cap] `agent/prompt_builder.py` 1043~1064줄, 크기 상한.
- [pb-trunc] `agent/prompt_builder.py` 1476~1507줄, 자르기와 표시.
- [pb-finders] `agent/prompt_builder.py` 1600~1771줄, 종류별 탐색과 우선순위.
- [pb-build] `agent/prompt_builder.py` 1773~1806줄, `build_context_files_prompt`.
- [hints], [hints-home], [hints-load] `agent/subdirectory_hints.py`.
- [sp-doc] `agent/system_prompt.py` 1~8줄.
- [loop-reuse], [loop-cwd] `agent/conversation_loop.py` 886~890줄, 978~1002줄.
- [compress] `agent/conversation_compression.py` 3005~3020줄.
- [runtime-cwd] `agent/runtime_cwd.py` 1~132줄.
- [cwd-placeholder] `gateway/cwd_placeholder.py`.
- [term-cwd] `gateway/session_terminal_cwd.py` 1~13줄.
- [routing] `gateway/profile_routing.py` 1~11줄.
- [svc-wd] `hermes_cli/gateway.py` 2915~2925줄.
- [guards] `tools/builtin/files/guards.py` 169~268줄.
- [safe-root] `agent/file_safety.py` 384~389줄.
- [wa] `approval/write_approval.py` 1~12줄.
- [toolsets-apply] `tools/toolsets.py` 554~645줄.
- [plugin-bundle] `tools/toolsets.py` 380~402줄, plugin platform의 암묵적 toolset.
- [tools-cli] `hermes_cli/subcommands/tools.py` 25~30줄.
- [shell-hooks] `agent/shell_hooks.py` 1~5줄.
- [threat] `approval/threat_patterns.py` 67~120줄.
- [memdir] `tools/memory_tool.py` 38~40줄.
- [gh-skill] `skills/software-development/github/SKILL.md`.

### 문서 원본 (v1.0.4, `apps/docs/content/en/`)

- [doc-ctx] `user-guide/features/context-files.md`.
- [doc-config-term], [doc-config-vol], [doc-config-ssh], [doc-config-disable], [doc-config-ctx] `user-guide/configuration.mdx`.
- [doc-sec] `user-guide/security.md`.
- [doc-mem] `user-guide/features/memory.md`.
- [doc-multi] `user-guide/multi-profile-gateways.md`.
- [doc-hooks] `user-guide/features/hooks.md`.
- [doc-deleg] `user-guide/features/delegation.md`.
- [doc-ckpt] `user-guide/checkpoints-and-rollback.md`.
- [doc-device] `user-guide/features/execution-on-this-computer.md`.
- [doc-toolsets] `reference/toolsets-reference.md`.
- [doc-tools] `reference/tools-reference.md`.
- [doc-slash] `reference/slash-commands.md`.
- [doc-cli-refresh] `reference/cli-commands.md`.
- [doc-profile-cmd] `reference/profile-commands.md`.

[release]: https://github.com/NousResearch/hermes-agent/releases/tag/v1.0.4
[live-ctx]: https://hermesagent.com/docs/user-guide/features/context-files
[issue-60440]: https://github.com/NousResearch/hermes-agent/issues/60440
[pr-58631]: https://github.com/NousResearch/hermes-agent/pull/58631
[v0225-guards]: https://github.com/NousResearch/hermes-agent/blob/bf0203a794a07aac3ff764972ab9087baa4e4f4e/tools/file_tools_write_guards.py#L189-L190
[pb-scan]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/prompt_builder.py#L87-L113
[pb-hermesmd]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/prompt_builder.py#L144-L153
[pb-remote]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/prompt_builder.py#L983-L1004
[pb-cap]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/prompt_builder.py#L1043-L1064
[pb-trunc]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/prompt_builder.py#L1476-L1507
[pb-finders]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/prompt_builder.py#L1600-L1771
[pb-build]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/prompt_builder.py#L1773-L1806
[hints]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/subdirectory_hints.py#L1-L29
[hints-home]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/subdirectory_hints.py#L164-L175
[hints-load]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/subdirectory_hints.py#L232-L336
[sp-doc]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/system_prompt.py#L1-L8
[loop-reuse]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/conversation_loop.py#L886-L890
[loop-cwd]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/conversation_loop.py#L978-L1002
[compress]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/conversation_compression.py#L3005-L3020
[runtime-cwd]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/runtime_cwd.py#L1-L132
[cwd-placeholder]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/gateway/cwd_placeholder.py#L15-L36
[term-cwd]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/gateway/session_terminal_cwd.py#L1-L13
[routing]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/gateway/profile_routing.py#L1-L11
[svc-wd]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/hermes_cli/gateway.py#L2915-L2925
[guards]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/tools/builtin/files/guards.py#L169-L268
[safe-root]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/file_safety.py#L384-L389
[wa]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/approval/write_approval.py#L1-L12
[toolsets-apply]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/tools/toolsets.py#L554-L645
[plugin-bundle]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/tools/toolsets.py#L380-L402
[tools-cli]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/hermes_cli/subcommands/tools.py#L25-L30
[shell-hooks]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/agent/shell_hooks.py#L1-L5
[threat]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/approval/threat_patterns.py#L67-L120
[memdir]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/tools/memory_tool.py#L38-L40
[gh-skill]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/skills/software-development/github/SKILL.md
[doc-ctx]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/features/context-files.md
[doc-config-term]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/configuration.mdx#L294-L310
[doc-config-vol]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/configuration.mdx#L795-L806
[doc-config-ssh]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/configuration.mdx#L602-L627
[doc-config-disable]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/configuration.mdx#L1113-L1140
[doc-config-ctx]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/configuration.mdx#L3458-L3497
[doc-sec]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/security.md
[doc-mem]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/features/memory.md
[doc-multi]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/multi-profile-gateways.md#L834-L944
[doc-hooks]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/features/hooks.md#L557-L583
[doc-deleg]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/features/delegation.md#L384-L386
[doc-ckpt]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/checkpoints-and-rollback.md#L10-L26
[doc-device]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/user-guide/features/execution-on-this-computer.md
[doc-toolsets]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/reference/toolsets-reference.md
[doc-tools]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/reference/tools-reference.md
[doc-slash]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/reference/slash-commands.md
[doc-cli-refresh]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/reference/cli-commands.md#L1935
[doc-profile-cmd]: https://github.com/NousResearch/hermes-agent/blob/3158e0779add50282a6fa69e16e4eb2a26a9a623/apps/docs/content/en/reference/profile-commands.md#L90
