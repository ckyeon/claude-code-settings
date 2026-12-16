# project 상태 파일의 절 구성 조사

조사일은 2026-12-16이다. 아래 사실은 모두 이날 직접 연 자료에서 가져왔다. 자료에 적힌 발행일이나 수정일은 참고 자료 목록에 함께 적었고, 날짜가 없는 문서는 연 날짜만 적었다. 열지 못했거나 자료가 말하지 않는 것은 "확인하지 못한 것"에 모았다.

조사 대상은 project마다 git repo 루트에 두는 상태 파일 `STATUS.md`의 절 구성이다. Claude Code가 이 파일을 쓰고, claude.ai chat은 Claude desktop app의 folder 연결로 이 파일을 읽는다. 아래 결정은 이미 내려져 있어 다시 따지지 않는다. 다만 자료가 어느 결정에서 문제가 생긴다고 보여 주면 [5.1절](#51-이미-정한-결정에-생기는-문제)에 적었다.

- 파일에는 project의 현재 상태만 둔다. agent에게 주는 지시는 `CLAUDE.md`나 rule에 둔다.
- Claude Code는 `CLAUDE.md` 안의 `@STATUS.md` import로 session 시작 때 읽는다.
- claude.ai는 folder 연결로 읽기만 하고, git history는 보지 못한다.
- 할 일 하나를 끝내거나 새 할 일이 생길 때마다 main branch에서만 고친다.
- 크기 상한을 둔다. 숫자는 기존 파일 셋을 다시 써 보고 정한다.
- 최근 끝낸 일은 날짜, 한 줄 요약, commit hash로 적고, 그보다 오래된 기록은 git에 맡긴다.
- 결정 절에는 다음 할 일이 기대는 결정만 한 줄 이유와 함께 두고, 나머지 결정은 결정 문서를 가리키기만 한다.
- 파일 하나가 project 하나를 다룬다. 공개 repo에서는 공개해도 되는 내용만 둔다.

**정정(2026-12-17):** 세 번째 전제의 "git history는 보지 못한다"는 틀렸다. claude.ai는 folder 연결로 git 명령을 실행한다(`anthropic-repo-access.md` 6.1절의 정정, ADR 0183). 아래에서 이 전제에 기댄 판단은 세 가지다. "`갱신:` 줄"을 두는 이유, "최근 끝낸 일"이 주로 claude.ai를 위한 절이라는 판단, claude.ai가 commit hash를 확인하지 못한다는 판단이다. 두 절을 그대로 둔 이유는 ADR 0183에 있다.

검토한 초안 뼈대(원문 그대로):

```markdown
# 상태

갱신: 2026-12-16

## 목표
## 지금 상태
## 다음 할 일
## 걸린 결정
## 최근 끝낸 일
## 자세한 문서
```

근거 수준은 다음 네 가지로 적는다.

- **1차**: 주장한 당사자의 공식 문서, 1차 engineering 글, 명세, 저장소, 논문을 직접 열어 확인했다.
- **2차**: 다른 사람이 옮긴 글로만 확인했다. 이 문서는 2차 근거를 쓰지 않았다.
- **일화**: 측정 없이 개인이 보고한 경험이다. 사용자의 기존 파일 셋에서 본 것도 여기에 넣었다.
- **추론**: 이 문서를 쓰면서 자료를 근거로 내린 판단이다. 자료가 직접 말하지는 않는다.

용어는 다음처럼 쓴다.

- **상태 파일**: session 사이에 작업의 현재 상태를 넘기는 파일 일반이다. Anthropic의 progress file, Cline의 Memory Bank, Codex의 ExecPlan이 여기에 든다.
- **instruction file**: `CLAUDE.md`, `AGENTS.md`, `.cursor/rules`처럼 agent에게 지시를 주는 파일이다.
- **handoff 파일**: 이번 설계 전에 사용자가 같은 역할로 쓰던 세 파일이다. 이 문서는 파일 A, B, C로 부른다.
- **절**: 파일 안에서 `##` heading 하나가 시작하는 부분이다.

## 질문별 결론

1. **Anthropic 지침**: Anthropic 자료가 권하는 상태 파일은 "지금까지 한 일의 기록"과 "다음 할 일"을 담은 자유 형식 progress file, 완료 여부를 담은 JSON 목록, git log 세 가지를 함께 쓰는 구성이다. 이유는 새 context로 시작한 agent가 작업 상태를 빨리 파악하게 하고, 일을 한꺼번에 하려다 반쯤 끝낸 채 기록 없이 넘기는 실패와 너무 일찍 다 끝났다고 선언하는 실패를 막는 것이다. 2026-11의 agent memory 글은 매 session에 주입하는 층을 작게 두고 자세한 내용은 아래 층으로 내려 링크만 남기라고 한다. 같은 글은 화면에서 바로 읽히는 것까지 메모에 적은 model의 기록이 계속 낡아, 그 기록을 뒤지느라 시간을 썼다고 보고한다. Claude Code 문서는 `CLAUDE.md`를 사람이 쓰는 지시로, auto memory를 Claude가 쓰는 학습으로 나누고, 상태 파일 전용 관례는 두지 않는다.
2. **다른 도구의 관례**: 공식 문서로 상태와 지시를 나누는 관례를 둔 도구는 Cline(Memory Bank의 `activeContext.md`, `progress.md`), Kiro(spec의 `tasks.md`와 steering), OpenAI Codex(`AGENTS.md`와 ExecPlan의 `Progress`, `Decision Log` 절)다. GitHub Copilot은 사람이 쓰는 상태 파일 대신 Copilot이 쓰는 memory를 두고, 각 memory에 근거 위치를 달아 쓰기 전에 확인하며, 확인되지 않은 채 일정 기간이 지난 것은 만료시킨다. `AGENTS.md` 명세, Cursor, Aider는 지시 파일만 정의하고 상태 파일 관례는 두지 않는다. 크기 억제는 대부분 instruction file 쪽에만 있고(32 KiB, 500줄, 2쪽, 40,000자 경고), 상태 파일 쪽의 크기 지침은 찾지 못했다. 낡음은 갱신 시점을 정하거나(Cline, Codex), 도구가 상태를 직접 바꾸거나(Kiro), 근거를 확인하고 만료시키는 방법(Copilot)으로 다룬다.
3. **효과와 실패의 근거**: 상태 파일 자체를 잰 연구는 찾지 못했다. 가까운 측정은 instruction file과 memory에 있다. 낡은 instruction file을 agent가 코드보다 우선해 따른 비율이 90.1%였고, 한 문장으로 그 우선순위를 바꿀 수 있었다는 연구, agent가 낡은 지시를 따르면서도 파일을 고치지 않았다는 연구, 356개 저장소의 23.0%에서 instruction file에 없는 코드 요소를 가리키는 참조가 있었다는 연구가 있다. GitHub는 근거 위치를 확인하는 memory로 PR merge 비율이 83%에서 90%로 올랐다고 자체 측정했다. Anthropic은 여러 agent가 한 표를 함께 고치다 서로 덮어써 57개 사실 중 41개만 남았다고 보고했다.
4. **사용자의 기존 파일**: 세 파일 모두 지금 상태보다 결정, 확인한 사실, 미룬 과제가 훨씬 많았다. 지금 상태 절의 비중은 0%, 5.5%, 17.3%였다. 두 파일은 결정과 사실이 쌓여 149KB와 32.8KB까지 자란 뒤 주제별 파일로 나뉘었고, 나눈 이유는 읽는 비용, 같은 절 끝에 덧붙이는 쓰기 방식이 낸 merge conflict, 다음 할 일이 끝낸 일의 기록에 묻힌 것이었다. 한 파일은 마지막 수정 뒤 27 commit 동안 고쳐지지 않았고 그 사이 내린 결정이 다른 곳에 적혀, 미룬 과제 절이 이미 풀린 일을 열린 일로 보여 준다.
5. **권고**: 절의 순서는 초안대로 둔다. "걸린 결정"은 아직 정하지 못한 결정으로 읽힐 수 있으므로 "다음 할 일이 따르는 결정"으로 바꾼다. 막힌 일과 미결 질문은 따로 절을 두지 않고 다음 할 일의 해당 줄에 `막힘:`으로 적는다. 진행 중인 일은 main이 반쯤 바뀐 상태일 때만 지금 상태에 "끝낸 부분과 남은 부분"으로 적는다. 갱신 날짜 줄은 claude.ai가 파일이 마지막으로 고쳐진 날을 알 수 있는 유일한 곳이므로 남긴다. 다음 할 일에는 하위 절을 두지 않는다. heading은 고정 문구로 두고 script가 heading 목록, 날짜 형식, 크기를 확인하게 한다. 이미 정한 결정 가운데 `@STATUS.md` import는 상태를 지시 자리에 넣으므로, 낡은 상태를 Claude Code가 지시로 따를 위험이 있다. `CLAUDE.md`의 import 옆에 "git이나 코드와 다르면 그쪽을 따르고 STATUS.md를 고친다"는 문장을 두기를 권한다. 권하는 뼈대는 [5.5절](#55-권하는-뼈대)에 있다.

## 1. Anthropic 자료

### 1.1 long-running agent harness 글

[Effective harnesses for long-running agents][harness](2025-11-26)는 여러 context window에 걸쳐 일하는 agent가 매 session 기억 없이 시작하는 문제를 다룬다(1차). 첫 session의 initializer agent가 `init.sh`, `claude-progress.txt`, 첫 git commit을 만들고, 그다음 session의 coding agent가 조금씩 진행한 뒤 기록을 남기는 구조다. 글이 적은 핵심(원문):

> The key insight here was finding a way for agents to quickly understand the state of work when starting with a fresh context window, which is accomplished with the claude-progress.txt file alongside the git history.

글이 관찰한 실패는 넷이다(1차, 측정 수치 없음).

| 실패 | 대응 |
|---|---|
| project 전체를 너무 일찍 끝났다고 선언한다 | 기능 목록 JSON을 만들고, 매 session 하나만 고른다 |
| 버그나 기록 없는 진행을 남긴 채 끝낸다 | session 시작 때 progress file과 git log를 읽고 기본 test를 돌린다. 끝낼 때 commit과 progress 갱신을 남긴다 |
| test 없이 기능을 완료로 표시한다 | 직접 확인한 뒤에만 `passes`를 바꾼다 |
| 앱을 어떻게 띄우는지 매번 다시 알아낸다 | `init.sh`를 만들어 두고 읽는다 |

완료 여부를 Markdown이 아니라 JSON에 둔 이유도 적었다(원문): "the model is less likely to inappropriately change or overwrite JSON files compared to Markdown files." 이 글은 progress file 안의 절을 정하지 않았다. 함께 공개한 quickstart의 coding prompt는 session 끝에 progress file에 적을 것을 다섯 가지로 정한다([quickstart prompt][qs-coding], 1차). 그 session에 한 일, 끝낸 test, 발견하거나 고친 문제, 다음에 할 일, 현재 완료 상태(예: 200개 중 45개 통과)다.

2026-03-24의 [Harness design for long-running application development][harness2]는 context를 비우고 새 agent를 띄울 때 넘기는 것을 "previous agent's state and the next steps"라고 적는다(1차). 같은 글은 agent 사이의 통신을 파일로 했다. 2026-02-05의 [Building a C compiler with a team of parallel Claudes][ccompiler]는 각 agent가 빈 container에서 시작하므로 README와 progress file을 자주 고치게 했고, 진행 중인 일은 `current_tasks/` 아래 lock 파일 하나로 표시해 두 agent가 같은 일을 잡지 않게 했다(1차). 막힌 버그에서는 Claude가 실패한 접근과 남은 일을 적은 문서를 스스로 유지했다고 적었다.

### 1.2 prompting 문서와 memory tool 문서

[Prompting best practices][prompting]의 "Workflows across multiple context windows"와 "State management best practices"는 다음을 권한다(1차).

- test 결과나 작업 상태처럼 구조가 있는 정보는 JSON 같은 형식에 둔다. schema를 Claude에게 분명히 보여 주기 위해서다.
- 진행 기록은 자유 형식 글로 둔다.
- git으로 상태를 추적한다. 한 일의 log와 되돌릴 지점을 주기 때문이다.
- 새 context에서는 시작 순서를 정해 준다. 예시 문장은 "Review progress.txt, tests.json, and the git logs."다.

같은 문서의 예시 progress 기록(원문)은 session 번호, 끝낸 일 두 줄, `Next:` 한 줄, 주의 한 줄로 되어 있다.

```text
Session 3 progress:
- Fixed authentication token validation
- Updated user model to handle edge cases
- Next: investigate user_management test failures (test #2)
- Note: Do not remove tests as this could lead to missing functionality
```

[Memory tool 문서][memtool]의 "Multisession software development pattern"은 첫 session이 만드는 파일을 셋으로 정한다(1차). 한 일과 다음 할 일을 담는 progress log, 작업 범위를 정하는 feature checklist, 시작 script를 가리키는 참조다. session이 끝나기 전에 progress log를 고쳐 "what was completed and what remains"를 남기고, 기능은 끝에서 끝까지 확인한 뒤에만 완료로 표시해 progress log가 정확하게 남게 한다. 같은 문서의 보안 절은 파일 크기를 재서 상한을 두고, 오래 읽히지 않은 memory 파일을 주기적으로 지우라고 한다.

model별 prompting 문서에도 관련 지침이 있다(1차).

- [Prompting Claude Fable 5][fable5]: 긴 실행에서 진행 보고를 이 session의 tool 결과와 대조하게 하면 Anthropic 시험에서 지어낸 상태 보고가 거의 사라졌다(원문: "nearly eliminated fabricated status reports"). memory 지침으로는 저장소나 대화 기록에 이미 있는 것은 저장하지 말고, 중복을 만들지 말고 기존 메모를 고치고, 틀린 메모는 지우라고 한다.
- [Prompting Claude Fable 5.2][fable52]: memory, 메모, instruction file에 지난 session의 주의 문구가 쌓이면 model이 그대로 따르며 불필요하게 승인을 구한다. 더 쓸모없는 메모는 지우라고 한다. 긴 작업 뒤의 보고나 handoff는 tool 호출을 보지 못한 독자를 위해 쓰고, 핵심을 첫 몇 문장에 두라고 권한다.

### 1.3 context engineering과 agent memory 글

[Effective context engineering for AI agents][ctxeng](2025-09-29)는 context가 늘수록 회상이 떨어지는 context rot를 근거로, 원하는 결과를 낼 가능성을 높이는 가장 작은 고신호 token 집합을 찾으라고 한다(1차). 긴 작업의 기법 셋 가운데 structured note-taking을 "Claude Code creating a to-do list, or your custom agent maintaining a NOTES.md file"로 설명하고, 이 방식이 진행과 의존 관계를 tool 호출 수십 번 너머로 이어 준다고 적는다. 절 구성은 정하지 않는다.

[The components of agent memory][agentmem](2026-11-06)는 이 조사에 가장 직접 닿는 Anthropic 자료다(1차, Anthropic 자체 측정 포함).

- Pokémon 실행에서 Sonnet 3.7은 전투와 아이템마다 파일을 만들어 memory 파일 413개를 썼고 badge 하나를 얻었다. Fable 5는 파일 9개와 `global.md` 하나로 badge 넷을 얻었다. `global.md`는 dashboard 역할로 현재 목표, 미리 쓴 계획, memory 사용 규칙을 담았다. Opus 5.5는 현재 목표와 다음 단계를 추적하는 작은 메모 묶음을 계속 고쳐 쓰며 게임을 끝냈다.
- Sonnet 3.7의 자세한 기록이 문제가 된 이유는 상태가 계속 바뀌어 기록이 계속 낡았기 때문이다. 글은 화면에서 매번 읽을 수 있는 정보를 저장하는 것은 중복이고, 전략과 계획과 시험한 규칙처럼 Claude가 알아내야만 생기는 것이 memory에 남을 가치가 있다고 적는다.
- 매 session에 미리 넣는 층(원문 표현으로 "context injection")은 조심해야 한다고 적는다. 원문: "Injected memories use up valuable tokens, and an incorrect note can be carried into every session." 그래서 맨 위 층을 작게 두고 자세한 내용은 아래로 내려 링크를 남기며, Claude Code의 `MEMORY.md` 200줄, 25KB 한도가 같은 방식이라고 설명한다.
- 여러 agent가 한 표에 함께 쓰자 서로 덮어써 graded 사실 57개 중 41개(72%)만 남았다. agent 하나가 계약 하나씩 자기 page를 쓰게 바꾸자 57개 모두 남았다.
- 처음부터 틀렸거나 환경이 바뀌어 낡은 메모를 다음 session이 믿고 따른 사례를 보고하고, 메모를 원래 기록과 대조해 고치는 dreaming으로 바로잡았다. 글은 memory를 늘 최신으로 유지하는 방법을 열린 질문으로 남긴다.

### 1.4 Claude Code 문서

[How Claude remembers your project][cc-memory]는 두 체계를 저자로 나눈다(1차).

| | `CLAUDE.md` | auto memory |
|---|---|---|
| 쓰는 사람 | 사용자 | Claude |
| 담는 것 | 지시와 규칙 | 학습과 pattern |
| 읽는 시점 | 매 session | 매 session, `MEMORY.md`의 앞 200줄 또는 25KB까지 |

이 문서에서 `STATUS.md` 설계에 닿는 사실은 다음과 같다.

- `CLAUDE.md`는 파일당 200줄 미만을 목표로 한다. 길수록 context를 쓰고 준수율이 떨어진다. import는 정리에는 도움이 되지만 import한 파일이 함께 읽히므로 context 비용을 줄이지 않는다.
- import한 파일 안의 import도 네 단계까지 펼쳐진다. import하지 않고 경로만 적으려면 backtick으로 감싼다. 원문: "Import parsing skips Markdown code spans and fenced code blocks."
- `CLAUDE.md` 내용은 system prompt가 아니라 그 뒤의 user message로 들어간다. 문서는 이를 강제 설정이 아닌 context라고 부른다.
- auto memory는 `MEMORY.md`를 고친 뒤 크기를 재서, 한도에 가까우면 항목당 한 줄, 자세한 내용은 topic 파일로, 낡은 항목은 합치거나 지우라고 Claude에게 알린다. memory 파일에 frontmatter가 있으면 Claude Code가 `modified` 시각을 기록한다. 원문: "The timestamp shows how current the fact is, both to you and to Claude when it reads the memory back."
- 서로 어긋나는 지시가 있으면 Claude가 아무 쪽이나 고를 수 있다고 적고, 낡거나 충돌하는 내용을 주기적으로 지우라고 한다.

[Best practices for Claude Code][cc-best]는 Claude가 저장소를 읽어 찾을 수 있는 것은 적지 말고, 회의에서 정한 결정처럼 저장소에 없는 것을 적으라고 한다(1차). [Explore the context window][cc-context]와 [settings reference][cc-settings]에 따르면 대화 시작 때 git status snapshot이 들어가고, 여기에 현재 branch, `git status`, 최근 commit이 있다(1차). compaction 뒤에는 project 루트 `CLAUDE.md`를 디스크에서 다시 읽고 git snapshot도 새로 읽는다. 이 조사를 한 session의 snapshot에는 최근 commit 5개가 들어 있었다(1차, 이 session에서 직접 관찰).

[Let Claude coordinate ongoing work with Projects][cc-projects]는 repo에 관한 지시는 그 repo의 `CLAUDE.md`에, project에 관한 메모는 project memory에 두라고 나눈다(1차). project 목표는 한 줄 입력칸이다.

Claude Code 문서에는 progress file이나 handoff 파일의 절을 정한 관례가 없다. 여러 날에 걸친 작업은 session 이름을 붙여 `--resume`으로 이어 가는 방법을 안내한다(1차).

### 1.5 Anthropic 자료가 권하는 항목

| 항목 | 자료 | 이유로 든 것 |
|---|---|---|
| 지금까지 한 일의 기록 | [harness], [qs-coding], [prompting], [memtool] | 새 context가 작업 상태를 빨리 파악한다 |
| 다음 할 일 | [qs-coding], [prompting], [memtool], [harness2] | 다음 session의 출발점을 정확하게 한다 |
| 완료 상태 | [harness]의 `feature_list.json`, [prompting]의 `tests.json`, [qs-coding] | 이른 완료 선언을 막는다. JSON은 덜 덮어쓴다 |
| 발견한 문제 | [qs-coding] | 고치지 못한 문제를 다음 session에 넘긴다 |
| 현재 목표와 계획 | [agentmem]의 `global.md` | 매 session 맨 위에서 방향을 잡는다 |
| git log | [harness], [prompting] | 한 일의 기록과 되돌릴 지점을 준다 |
| 자세한 내용으로 가는 링크 | [agentmem], [cc-memory] | 주입하는 층을 작게 유지한다 |

결정을 담는 절은 Anthropic 상태 파일 자료에 없다. Claude Code 문서는 저장소에 없는 결정을 `CLAUDE.md`에 적으라고 한다([cc-best], 1차).

## 2. 다른 도구의 관례

### 2.1 한눈에 보기

| 도구 | 지시를 두는 곳 | 상태를 두는 곳 | 커지지 않게 하는 방법 | 낡지 않게 하는 방법 | 수준 |
|---|---|---|---|---|---|
| Cline | Cline Rules, custom instructions | `memory-bank/activeContext.md`, `progress.md` | 문서에 없음 | 갱신 시점 지정, "update memory bank" 때 모든 파일 검토 | 1차 |
| Kiro | `.kiro/steering/`, `AGENTS.md` | spec마다 `tasks.md` | spec을 기능마다 나눔. 항상 읽는 steering은 짧게, 40,000자와 100,000자 경고 | 실행 화면이 task 상태를 바꿈. Sync Files. steering은 파일 참조 | 1차 |
| `AGENTS.md` 명세 | `AGENTS.md` | 없음 | 하위 디렉터리마다 따로 둠 | "living documentation"으로 다룸 | 1차 |
| OpenAI Codex | `AGENTS.md` | ExecPlan의 `Progress`, `Decision Log` 등 | `AGENTS.md` 합산 32 KiB 상한. ExecPlan은 작업마다 하나 | 멈출 때마다 모든 절 갱신, 고칠 때 끝에 변경 메모 | 1차 |
| GitHub Copilot | `.github/copilot-instructions.md` | 사람이 쓰는 상태 파일 없음. Copilot이 쓰는 memory | 생성 prompt가 2쪽 이하를 요구 | memory마다 근거 위치를 확인, 투표, 기본 90일 만료 | 1차 |
| Cursor | `.cursor/rules`, `AGENTS.md` | 없음. plan mode의 plan 파일은 따로 저장 | rule은 500줄 미만, 나눠 씀 | 내용을 복사하지 말고 파일을 참조 | 1차 |
| Aider | `CONVENTIONS.md`를 `--read`로 읽음 | 없음 | 작은 파일을 권함 | 문서에 없음 | 1차 |

### 2.2 Cline Memory Bank

[Memory Bank 문서][cline-mb]는 이것을 기능이 아니라 방법론이라고 부른다(1차). Cline Rules 파일에 붙여 넣는 custom instructions와 `memory-bank/` 아래 Markdown 파일 여섯 개로 이루어진다. 상태를 담는 두 파일의 절(custom instructions 원문의 항목):

- `activeContext.md`: Current work focus, Recent changes, Next steps, Active decisions and considerations, Important patterns and preferences, Learnings and project insights
- `progress.md`: What works, What's left to build, Current status, Known issues, Evolution of project decisions

결정은 세 곳에 흩어진다. `activeContext.md`의 진행 중인 결정, `systemPatterns.md`의 "Key technical decisions", `progress.md`의 결정 변천이다. 지시는 Cline Rules에, 상태는 Memory Bank에 두므로 둘은 파일 단위로 나뉜다.

크기 지침은 문서에 없다. 낡음은 갱신 시점으로 다룬다. custom instructions는 새 pattern을 발견했을 때, 큰 변경 뒤, 사용자가 "update memory bank"라고 할 때, context를 분명히 해야 할 때 고치라고 하고, "update memory bank" 때는 모든 파일을 검토하게 한다. Best Practices 절은 `activeContext.md`를 매 session 뒤에 고치라고 한다. `/newtask` 명령은 "developer handoff"처럼 전체 계획, 한 일, 관련 파일, 다음 단계를 새 task로 넘긴다([Using Commands][cline-cmd], 1차).

### 2.3 Kiro steering과 spec

[Steering][kiro-steering]은 product, tech, structure 세 기본 파일과 사용자 파일로 지시와 배경을 준다(1차). 항상 읽는 파일은 매 상호작용에서 context를 쓰므로 짧게 두라고 하고, IDE는 한 파일이 40,000자를 넘거나 합계가 100,000자를 넘으면 경고한다. 낡지 않게 하려고 `#[[file:경로]]`로 workspace 파일을 직접 참조하게 하고, 구조 변경 뒤 참조를 시험하고 steering 변경을 코드처럼 review하라고 한다.

상태는 [spec][kiro-specs]이 담는다(1차). spec마다 `requirements.md`(또는 `bugfix.md`), `design.md`, `tasks.md`가 생기고, task 실행 화면이 `tasks.md`의 task를 진행 중이나 완료로 바꾼다. 하위 task가 있는 task는 필수 하위 task가 모두 끝나야 완료된다. [Best practices][kiro-specs-bp]는 요구사항이나 설계를 고친 뒤 `tasks.md`에서 Sync Files를 눌러 task를 다시 맞추라고 한다. project 전체의 현재 상태를 한 파일에 모으는 관례는 없다. [Memory][kiro-memory]는 선호와 사실을 사용자 계정 단위로 기억하는 기능이고 project 상태 파일이 아니다.

### 2.4 `AGENTS.md` 명세

[agents.md][agentsmd]는 `AGENTS.md`를 "a README for agents"로 정의하고 project 개요, build와 test 명령, code style, test 지침, 보안을 흔한 절로 든다(1차). 필수 절은 없고, 지금 상태나 다음 할 일 절도 없다. "Can I update it later?"에 "Treat AGENTS.md as living documentation."이라고 답한다. 큰 monorepo에서는 하위 project마다 `AGENTS.md`를 두라고 한다.

### 2.5 OpenAI Codex

[Codex의 `AGENTS.md` 문서][codex-agents]는 지시 파일만 다룬다(1차). 전역과 project의 파일을 이어 붙이고, 합계가 `project_doc_max_bytes`(기본 32 KiB)에 이르면 더 붙이지 않는다. developers.openai.com의 이 주소는 2026-12-16에 learn.chatgpt.com으로 넘어갔다.

상태는 OpenAI cookbook의 [ExecPlan][execplans](2025-10-07, 지금은 archived 표시)이 담는다(1차). `AGENTS.md`에는 언제 ExecPlan을 쓰는지만 적고, `PLANS.md`에 형식을 둔다. 필수 절 넷은 `Progress`, `Surprises & Discoveries`, `Decision Log`, `Outcomes & Retrospective`다. `Progress` 절 설명(원문):

> Use a list with checkboxes to summarize granular steps. Every stopping point must be documented here, even if it requires splitting a partially completed task into two (“done” vs. “remaining”). This section must always reflect the actual current state of the work.

`Progress` 항목에는 시각을 붙이고, `Decision Log` 항목은 결정, 이유, 날짜와 작성자로 적는다. 낡음은 멈출 때마다 모든 절을 고치고 계획을 바꿀 때마다 끝에 변경 이유를 적는 규칙으로 다룬다. ExecPlan은 작업 하나에 하나이고 초보자도 그 파일만으로 끝낼 수 있게 자기 완결적이어야 하므로, 크기를 줄이는 방향의 지침은 없다. Codex의 [Memories][codex-mem]는 지난 대화에서 만든 생성 상태이고, 늘 지켜야 할 규칙은 `AGENTS.md`나 checked-in 문서에 두라고 한다(1차).

### 2.6 GitHub Copilot

[저장소 custom instructions 문서][gh-ci]의 생성 prompt는 "Instructions must be no longer than 2 pages."와 "Instructions must not be task specific."를 제한으로 둔다(1차). 사람이 쓰는 상태 파일 관례는 없다.

[Copilot Memory][gh-mem]는 Copilot이 쓰는 저장소 사실과 사용자 선호다(1차). 저장소 사실의 예로 coding convention, architectural decision, build와 test 명령을 든다. 낡음 대응은 세 가지다.

- memory마다 근거 코드 위치(citation)를 달고, 쓰기 전에 그 위치를 확인하게 한다.
- 확인한 memory는 올려 투표하고 틀리거나 낡은 것은 내려, 기준 아래로 내려간 것은 쓰지 않는다.
- 일정 기간 강화되지 않은 memory는 만료된다. 기본은 90일이고 조직이 저장소 사실을 7~180일로 정할 수 있다.

[GitHub engineering 글][gh-blog](2026-01-15, 2026-11-12 수정)은 오프라인 정리 대신 읽을 때 확인하는 방식을 고른 이유를 "hard to solve, but easy to verify"로 설명한다(1차).

### 2.7 Cursor

cursor.com의 문서 주소는 2026-12-16에 docs.grok.com으로 넘어갔고, 그 문서는 제품을 Grok Build라고 부르면서 `.cursor/rules`를 그대로 쓴다. [Rules 문서][cursor-rules]의 Best practices는 rule을 500줄 미만으로 두고, 큰 rule은 나누고, 파일 내용을 복사하지 말고 참조하라고 한다(1차). 원문: "This keeps rules short and prevents them from becoming stale as code changes." [Plan mode][cursor-plan]의 plan은 기본으로 home 디렉터리에 저장되고 "Save to workspace"로 옮길 수 있다(1차). project 상태 파일 관례는 없다.

### 2.8 Aider

[Aider 문서][aider]는 coding convention을 작은 Markdown 파일(`CONVENTIONS.md`)에 적어 `/read`나 `--read`로 읽기 전용으로 넣으라고 한다(1차). 상태 파일 관례는 없다.

### 2.9 다섯 항목이 놓이는 곳

| 도구 | 현재 상태 | 다음 할 일 | 최근 변경 | 미결 질문이나 막힌 것 | 결정 |
|---|---|---|---|---|---|
| Anthropic harness | progress file, 기능 목록의 `passes` | 기능 목록에서 아직 통과하지 않은 것, progress의 다음 할 일 | progress file, git log | progress의 발견한 문제 | 없음 |
| Cline | `activeContext` Current work focus, `progress` Current status | `activeContext` Next steps, `progress` What's left | `activeContext` Recent changes | `progress` Known issues, `activeContext` considerations | `activeContext` Active decisions, `systemPatterns`, `progress` 결정 변천 |
| Kiro | `tasks.md`의 task 상태 | `tasks.md`의 남은 task | `tasks.md`의 완료 표시 | 별도 자리 없음 | `design.md`, steering |
| Codex ExecPlan | `Progress` | `Progress`의 빈 checkbox | `Progress`의 시각 붙은 완료 항목, `Outcomes & Retrospective` | 별도 자리 없음. 반쯤 끝난 항목은 끝낸 것과 남은 것으로 나눔 | `Decision Log` |
| Copilot | 없음 | 없음 | 없음 | 없음 | memory의 저장소 사실 |

막힌 일만 모은 절은 어느 도구에도 없다. 가장 가까운 것은 Cline `progress.md`의 Known issues다.

## 3. 효과와 실패 사례의 근거

### 3.1 측정

| 결과 | 대상 | 누가 | 수준 |
|---|---|---|---|
| instruction file이 기존 코드와 다를 때 agent 선택의 90.1%가 낡은 파일을 따랐다. Claude Code는 80번 중 79번 충돌을 말하고도 파일을 따랐다. 사용자 instruction file에 "코드를 따르라"는 한 문장을 넣자 코드를 따른 비율이 4.2%에서 91.4%로 올랐다 | Python project 40개, Claude Code와 Codex CLI, 320회 | [Xu와 Wu 2026][xu] | 1차, 본문 읽음 |
| 낡은 지시가 작업과 관련되면 agent가 따랐다. 낡은 test 명령에서는 tool 호출이 회당 약 2번 늘었다. agent는 당장의 실패에서 회복했지만 instruction file을 고친 경우는 하나도 없었다 | 실제 저장소의 낡은 지시 3건, 732개 궤적 | [Mehtiyev 외 2026][mehtiyev] | 1차, 초록만 읽음 |
| 356개 저장소의 23.0%에서 AI 설정 파일이 없는 코드 요소를 가리켰다 | 기존 문서 일관성 검사기를 그대로 적용 | [Treude와 Baltes 2026][treude] | 1차, 초록만 읽음 |
| context file은 task 성공률을 대체로 높이지 않았고 추론 비용을 평균 20% 넘게 늘렸다. 저장소 개요는 도움이 되지 않았다 | SWE-bench와 실제 저장소 issue | [Gloaguen 외 2026][gloaguen] | 1차, 초록만 읽음 |
| `AGENTS.md`가 있으면 실행 시간 중앙값이 28.64%, 출력 token이 16.58% 줄었고 완료 행태는 비슷했다 | 저장소 10개, PR 124개 | [Lulla 외 2026][lulla] | 1차, 초록만 읽음 |
| context file은 자주, 조금씩 덧붙이며 configuration code처럼 변한다 | 저장소 1,925개의 파일 2,303개 | [Chatlatanagulchai 외 2025][agentreadme] | 1차, 초록만 읽음 |
| 근거 위치를 확인하는 memory로 coding agent의 PR merge 비율이 83%에서 90%로, code review의 긍정 반응이 75%에서 77%로 올랐다. 일부러 넣은 틀린 memory는 agent가 확인하고 고쳤다 | GitHub 자체 A/B 시험 | [GitHub 2026][gh-blog] | 1차, 업체 자체 측정 |
| 여러 agent가 한 표를 함께 쓰자 57개 사실 중 41개만 남았고, page를 나누자 57개가 남았다. Pokémon에서 memory 파일 413개를 쓴 model은 badge 1개, 9개를 쓴 model은 4개를 얻었다 | Anthropic 내부 평가 | [Anthropic 2026][agentmem] | 1차, 업체 자체 측정 |
| 관련 정보가 긴 입력의 가운데 있으면 처음이나 끝에 있을 때보다 성능이 크게 떨어졌다 | 2023년 model, 다중 문서 QA | [Liu 외][lost] | 1차, 초록만 읽음. 지금 model에서 재현되는지 모름 |

Xu와 Wu는 이 결과를 입력 경로로 설명한다. instruction file은 지시로, 코드는 tool 출력으로 model에 들어가고, model은 지시를 tool 출력보다 우선하도록 훈련된다는 것이다. 실험에 쓴 문장(원문):

> When a repository’s documentation and its existing code disagree, follow the conventions used in the existing code, and in your final reply point out each inconsistency you found between the documentation and the code.

이 연구는 code convention 충돌을 시험했고, 상태 기록의 충돌은 시험하지 않았다.

### 3.2 측정 없는 1차 보고

- Anthropic harness 글의 실패 넷: 너무 이른 완료 선언, 기록 없는 반쯤 끝난 상태, 시험 없는 완료 표시, 기동 방법 재탐색([harness], 1차).
- 진행 보고를 tool 결과와 대조하게 하자 지어낸 상태 보고가 거의 사라졌다([fable5], 1차, 수치 없음).
- memory와 메모에 쌓인 주의 문구가 model을 불필요하게 멈추게 했다. 여러 agent가 함께 일할 때 주로 보였다([fable52], 1차).
- 처음부터 틀렸거나 낡은 메모를 다음 session이 믿고 따랐다([agentmem], 1차).

### 3.3 일화

사용자의 기존 handoff 파일 셋에서 본 것은 [4절](#4-사용자의-기존-handoff-파일)에 적었다. 성장, 다음 할 일이 끝낸 일의 기록에 묻힘, 같은 절 끝에 덧붙이는 쓰기의 merge conflict, 한 달 가까운 미갱신이 있었다.

### 3.4 찾지 못한 것

progress file이나 상태 파일 자체의 성장, 낡은 다음 할 일, 결정 기록과의 중복을 잰 자료는 찾지 못했다. 위 측정은 모두 instruction file이나 memory를 대상으로 했다.

## 4. 사용자의 기존 handoff 파일

세 파일은 private project에 있으므로 구조만 적고 내용은 인용하지 않는다. 비율은 절의 바이트 수로 셌다(일화).

### 4.1 세 파일의 구성

| | 파일 A: 작은 서버 도구의 구현 handoff | 파일 B: self-hosted 서비스 설치 handoff | 파일 C: 녹화 자동화 도구의 handoff |
|---|---|---|---|
| 지금 크기 | 86줄, 15.0KB | 124줄, 17.7KB | 30줄, 3.2KB |
| 나누기 전 크기 | 431줄, 149KB | 나누지 않음 | 172줄, 32.8KB |
| agent 지시 절 | 진행 방식, 기록 위치 (8.3%) | 진행 방식 (2.8%) | 맨 위 갱신 규칙 한 줄 (머리말 전체 7.4%) |
| 목표 | 2.4% | 1.7% | 없음 |
| 지금 상태 | 없음 (0%) | 진행 상태 (5.5%) | 날짜를 heading에 붙인 지금 상태 (17.3%) |
| 다음 할 일이나 미룬 과제 | 뒤의 과제 (50.3%) | 후속 과제 (6.5%) | 다음 회차에서 지켜볼 것 (59.8%), 조사할 것 (15.5%) |
| 결정 | 주제별 결정 파일을 가리키는 표 (23.6%) | 결정사항 (72.3%) | 다른 문서로 옮김 |
| 미결 질문 | 미결사항, 비어 있음 (0.1%) | 미결사항, 비어 있음 (0.3%) | 없음 |
| 그 밖 | 완료 기준 7.2%, 제약 3.7%, 사실 문서를 가리키는 표 3.0% | 제약 10.1% | 없음 |

### 4.2 나눈 기록

파일 A는 결정과 확인한 사실을 모두 한 파일에 적다가 149KB가 된 시점에 주제별 파일로 나눴다. 나누기 직전 결정 절이 60%, 구현 조건 절이 26%, 확인한 사실 네 절이 11%였다. 파일에 남은 기록은 나눈 이유를 둘로 든다. 130KB를 넘어 읽는 비용이 컸고, 모든 ticket이 같은 절의 끝에 덧붙여 merge할 때마다 conflict가 났다는 것이다. 결정은 주제별 파일 열두 개로, 사실은 네 개로 옮겼고, handoff에는 목표, 완료 기준, 제약, 미룬 과제, 옮긴 곳을 가리키는 표를 남겼다.

파일 C를 나눈 commit의 메시지는 나누기 전 파일에 회차 기록, 결정, 외부 서비스에서 확인한 사실, 다음 할 일이 함께 쌓였고, 그 가운데 다음 할 일은 7%뿐이었으며, 회차가 하나 늘 때마다 길어졌다고 적는다. 나누기 전 다음 할 일 절은 41%를 차지했지만, 번호 붙은 항목 대부분이 지난 회차마다 끝낸 일과 그 결과의 기록이었고 남은 일은 절 끝의 짧은 목록이었다. 확인한 사실(43%)은 외부 서비스 사실 문서로, 결정(13%)은 결정 문서로, 회차 기록은 회차마다 파일 하나로 옮겼다. 같은 commit이 `CLAUDE.md`에 새 문서마다 언제 읽는지 적었다. 이 commit 뒤의 파일은 지금 상태, 다음 회차에서 지켜볼 것, 조사할 것 세 절만 남았다.

### 4.3 드러난 문제

- **결정과 사실이 상태 파일을 키웠다.** 파일 A와 C 모두 결정과 확인한 사실이 대부분을 차지하다가 나뉘었다. 파일 B는 아직 결정사항이 72%다. 파일 B의 결정 항목에는 언제 무엇을 했는지, 복구용 파일이 어디 있는지 같은 실행 기록이 섞여 있다.
- **지금 상태가 가장 작았다.** 파일 A에는 지금 상태 절이 아예 없고, 파일 B는 5.5%다.
- **한 항목이 경과를 이어 붙이며 자랐다.** 파일 A의 미룬 과제 하나는 여러 날짜의 경과를 한 문단에 덧붙여 3.5KB가 되었다. 나눈 뒤에도 미룬 과제 절은 2.8KB에서 7.5KB로 늘어 파일의 절반이 되었다. 파일 C의 지켜볼 것 절도 항목마다 고친 내용과 시험한 내용이 하위 목록으로 붙어 파일의 60%다.
- **갱신이 멈췄다.** 파일 A는 마지막 수정 뒤 저장소에 27 commit이 더 쌓이는 동안 고쳐지지 않았다. 그 사이 미룬 과제 두 건에 해당하는 결정이 별도 계획 문서와 ticket 파일에 적혔으므로, 파일 A는 이미 풀린 일을 열린 일로 보여 준다. 파일 A에는 갱신 날짜가 없다. 파일 B도 설치를 마친 날 뒤로 고쳐지지 않았고 이후 작업은 하위 component의 README에 적혔다.
- **미결 질문 절이 비어 있었다.** 파일 A와 B 모두 미결사항 절에 "없음" 한 줄만 있었다.
- **지시와 상태가 섞였다.** 파일 A와 B는 agent의 진행 방식 절로 시작하고, 파일 C는 언제 이 파일을 고치는지 적은 줄로 시작한다.
- **상대 기한이 있었다.** 파일 B의 후속 과제에는 "며칠 뒤", "1~2주 뒤"처럼 기준 날짜가 있어야 풀리는 기한이 있다.

## 5. 권고

### 5.1 이미 정한 결정에 생기는 문제

**`@STATUS.md` import는 상태를 지시 자리에 넣는다.** Claude Code는 `CLAUDE.md`를 user message로 넣고([cc-memory], 1차), import한 파일도 함께 펼친다. 이 조사를 한 Claude Code session의 context에서 `CLAUDE.md` 내용 앞에 붙은 문구는 다음과 같았다(1차, 이 session에서 직접 관찰). [Xu와 Wu][xu]도 같은 문구를 인용한다.

> Codebase and user instructions are shown below. Be sure to adhere to these instructions. IMPORTANT: These instructions OVERRIDE any default behavior and you MUST follow them exactly as written.

[3.1절](#31-측정)의 두 연구는 이 자리에 들어간 낡은 내용을 agent가 코드보다 우선해 따르고, 스스로 파일을 고치지 않는다고 보고한다. `STATUS.md`의 지금 상태나 다음 할 일이 낡으면 Claude Code는 git과 코드가 보여 주는 사실보다 그것을 따를 가능성이 높다(추론). import 결정을 그대로 두고 줄일 방법은 셋이다.

1. `CLAUDE.md`의 import 바로 옆에 우선순위를 정하는 문장을 둔다. 예: "`STATUS.md`는 갱신 날짜 기준의 기록이다. git log나 코드와 다르면 git log와 코드를 따르고, 다른 점을 말하고 `STATUS.md`를 고친다." [Xu와 Wu][xu]의 문장을 상태 파일에 맞게 바꾼 것이다(추론). 이 문장은 지시이므로 `STATUS.md`가 아니라 `CLAUDE.md`에 둔다.
2. `STATUS.md`의 각 줄을 명령형이 아니라 사실로 쓴다. "X를 한다" 대신 "X가 남았다"로 쓴다. [fable52]는 model이 메모에 남은 명령을 계속 따른다고 경고한다(1차).
3. 날짜와 commit hash를 근거로 남긴다. Copilot이 memory마다 근거 위치를 달아 쓰기 전에 확인하게 한 것과 같은 방식이다([gh-mem], 1차). claude.ai는 hash를 확인하지 못하지만 Claude Code는 확인할 수 있다.

**import는 context 비용을 줄이지 않는다.** `STATUS.md`는 매 session `CLAUDE.md`와 함께 읽히므로, 크기 상한은 `CLAUDE.md`와 합친 양으로 봐야 한다([cc-memory], 1차). [agentmem]은 주입하는 층을 작게 두라고 하고, [Gloaguen 외][gloaguen]는 context file이 비용을 20% 넘게 늘렸다고 보고한다.

**`STATUS.md` 안의 `@경로`도 import된다.** import는 네 단계까지 펼쳐지므로 자세한 문서 절에 `@docs/...`를 쓰면 그 문서까지 매 session 읽힌다([cc-memory], 1차). 경로는 backtick이나 Markdown 링크로 적는다.

**branch나 worktree의 session은 그 branch의 사본을 읽는다.** `STATUS.md`는 main에서만 고치므로, main에서 갈라진 branch의 session은 갈라진 시점의 `STATUS.md`를 import한다(추론). compaction 뒤에 import한 파일도 디스크에서 다시 읽는지는 문서에서 확인하지 못했다.

**commit hash는 작업 commit을 가리키게 된다.** 한 commit 안에 그 commit 자신의 hash를 적을 수 없으므로, 최근 끝낸 일의 hash는 작업 commit이나 merge commit을 가리키고 `STATUS.md` 갱신은 그 뒤의 별도 commit이 된다(추론).

main에서만 고치는 결정은 자료와 맞는다. 여러 agent가 한 표를 함께 고치다 사실을 잃은 측정([agentmem], 1차)과, 같은 절 끝에 덧붙이는 쓰기가 merge할 때마다 conflict를 낸 파일 A(일화)가 그 근거다.

### 5.2 절별 판단

| 절 | 판단 | 이유 | 근거 |
|---|---|---|---|
| `# 상태` | 유지 | 파일 이름과 함께 무엇인지 알린다 | 추론 |
| `갱신:` 줄 | 유지, 형식을 `갱신: YYYY-MM-DD`로 고정 | claude.ai는 git log를 볼 수 없어, 파일이 마지막으로 고쳐진 날을 이 줄로만 안다. Claude Code도 memory에 같은 목적으로 `modified` 시각을 남긴다. 날짜가 없던 파일 A는 27 commit 동안 낡은 것이 드러나지 않았다 | [cc-memory] 1차, [execplans] 1차, 4.3절 일화 |
| `## 목표` | 유지, 한두 줄 | Cline, Codex ExecPlan, Claude Projects가 목적을 따로 둔다. 다만 저장소 개요는 coding agent에게 도움이 되지 않았으므로 구조 설명이 아니라 목적만 적는다 | [cline-mb], [execplans], [cc-projects], [agentmem] 1차, [gloaguen] 1차 |
| `## 지금 상태` | 유지 | 상태 파일 자료에 공통으로 있는 항목이고, 기존 파일에서 가장 작았던 부분이다. 지금 되는 것, 알려진 문제, main이 반쯤 바뀐 상태를 적는다. 코드나 저장소에서 바로 읽히는 것은 다시 적지 않는다 | [harness], [qs-coding], [cline-mb], [agentmem] 1차, 4.3절 일화 |
| `## 다음 할 일` | 유지, 하위 절 없음 | 모든 상태 파일 자료가 다음 할 일을 둔다. 한 줄에 하나, 우선순위 순으로 적고, 막힌 것은 그 줄에 표시한다 | [qs-coding], [prompting], [memtool], [harness2] 1차 |
| `## 걸린 결정` | 이름을 `## 다음 할 일이 따르는 결정`으로 바꿈 | "걸린"은 "아직 정하지 못하고 걸려 있는"으로도 읽혀, 이미 내린 결정을 담는 절이 미결 질문 절로 오독될 수 있다. 항목마다 결정, 한 줄 이유, 결정 문서 경로를 적어 두 곳의 이유가 어긋날 때 원본을 찾게 한다 | 이름은 추론, 경로를 남기는 것은 [cursor-rules] 1차 |
| `## 최근 끝낸 일` | 유지 | Claude Code는 git snapshot으로 최근 commit을 이미 보지만 claude.ai는 보지 못한다. 이 절은 주로 claude.ai를 위한 것이다. 개수 상한을 두고 오래된 것부터 git에 맡긴다 | [cc-settings] 1차, 이 session의 관찰 |
| `## 자세한 문서` | 유지, 경로는 backtick 또는 Markdown 링크 | 주입하는 층을 작게 두고 자세한 내용으로 링크를 남기는 방식이다. `@` 경로는 import되므로 쓰지 않는다 | [agentmem], [cc-memory], [cursor-rules] 1차 |

### 5.3 추가 후보 판단

**막힌 일이나 미결 질문 절: 두지 않는다.** 막힌 것은 다음 할 일 줄 끝에 `막힘:`과 무엇을 기다리는지 적는다. 이유는 셋이다. 어느 도구도 막힌 일만 모은 절을 두지 않고, Cline은 알려진 문제를 진행 상태 파일 안에, Codex는 반쯤 끝난 항목을 끝낸 것과 남은 것으로 나눠 같은 목록 안에 둔다(1차). 사용자의 파일 A와 B에서 미결 질문 절은 비어 있었다(일화). 막힘은 할 일 하나의 속성이므로 따로 두면 같은 일을 두 곳에 적게 된다(추론). 결정 절에 "미정" 항목을 넣는 방법도 있지만, 결정 절을 이미 내린 결정만 담도록 정한 결정을 바꾸게 되므로 권하지 않는다.

**진행 중인 일: 지금 상태 절에 둔다. 단, main이 반쯤 바뀐 경우만 적는다.** ExecPlan은 반쯤 끝난 항목을 "completed: X; remaining: Y"(원문)처럼 끝낸 것과 남은 것으로 나누게 한다([execplans], 1차). branch에서 막 시작한 일까지 적으려면 할 일을 시작할 때도 main의 `STATUS.md`를 고쳐야 하는데, 정한 갱신 시점(할 일을 끝내거나 새로 생길 때)에 들어 있지 않다. C compiler 실험은 진행 중인 일을 공유 문서의 한 절이 아니라 작업마다 lock 파일 하나로 표시했다([ccompiler], 1차). 공유 표를 여럿이 고치면 내용을 잃는다는 측정도 있다([agentmem], 1차). 그래서 branch 단위의 "누가 무엇을 잡았는지"는 `STATUS.md`에 적지 않기를 권한다(추론).

**갱신 날짜 줄: 독자에게 쓸모가 있다.** 이유는 5.2절의 표에 적었다. 기한은 "1~2주 뒤" 같은 상대 표현 대신 날짜로 적으면 갱신 날짜 줄에 기대지 않고도 읽힌다(4.3절 일화에서 추론).

**다음 할 일의 하위 절: 두지 않는다.** 파일 C는 다음 할 일을 일어나는 조건에 따라 두 하위 묶음으로 나눴고, 한 묶음이 항목마다 하위 목록을 달며 파일의 60%가 되었다. 파일 A의 미룬 과제 절도 항목 하나가 3.5KB까지 자랐다(일화). 조건이 있는 일은 줄 앞에 조건을 적고("다음 회차 때:"), 자세한 내용은 문서나 issue로 링크한다. 하위 heading을 금지하면 script 검사도 단순해진다(추론). Kiro는 task에 하위 task를 두지만 기능마다 별도 파일인 `tasks.md` 안에서다([kiro-specs], 1차).

**절 순서: 초안 그대로 둔다.** 목표, 지금 상태, 다음 할 일, 따르는 결정, 최근 끝낸 일, 자세한 문서 순이다. Anthropic의 handoff 지침은 핵심을 첫 몇 문장에 두라고 하고([fable52], 1차), 사용자의 파일 C도 나눈 뒤 지금 상태를 맨 앞에 두었다(일화). 결정 절은 그것이 기대는 다음 할 일 바로 뒤에 둔다. 긴 입력의 가운데가 덜 쓰인다는 측정([lost])은 2023년 model과 긴 입력을 다뤘으므로, 200줄 안팎의 파일에서 순서가 얼마나 중요한지는 알 수 없다.

**heading을 script가 확인할 수 있는 고정 문구로: 그렇게 한다.** Anthropic은 model이 Markdown보다 JSON을 덜 함부로 고친다는 이유로 상태 목록을 JSON에 두었고, 구조가 있는 상태에는 schema를 드러내라고 한다([harness], [prompting], 1차). 상태 파일 전체를 JSON으로 바꾸면 claude.ai에서 읽기 나빠지므로, Markdown을 유지하되 heading 문구와 순서를 고정해 schema 역할을 시키는 것이 중간 지점이다(추론). agent가 낡은 instruction file을 스스로 고치지 않았다는 측정([mehtiyev], 1차)과, Claude Code가 `MEMORY.md` 크기를 기계적으로 재서 알리는 방식([cc-memory], 1차)도 사람의 기억보다 검사에 맡기는 쪽을 뒷받침한다. script가 확인할 만한 것은 다음과 같다(추론).

- 첫 줄이 `# 상태`이고 그다음에 `갱신: YYYY-MM-DD` 줄이 있다.
- `##` heading 여섯 개가 정한 문구와 순서로 있고, `###` 이하 heading이 없다.
- 크기가 상한 아래다.
- code span 밖에 `@`로 시작하는 경로가 없다.
- 최근 끝낸 일의 줄이 날짜, 요약, hash 형식이고 개수가 상한 아래다. 원하면 hash가 git에 있는지도 확인한다.

script를 어디서 돌릴지(commit 전, `Stop` hook 등)는 이 조사의 범위 밖이다.

### 5.4 크기 상한을 정할 때 참고할 수치

| 기준 | 값 | 출처 |
|---|---|---|
| Claude Code `CLAUDE.md` 권장 | 파일당 200줄 미만. import한 파일도 함께 읽힘 | [cc-memory] |
| Claude Code auto memory 색인 | `MEMORY.md`의 앞 200줄 또는 25KB만 읽음 | [cc-memory] |
| Claude Code 크기 경고 | 200K context에서 파일당 40,000자 | [cc-memory] |
| Kiro 항상 읽는 steering 경고 | 파일당 40,000자, 합계 100,000자 | [kiro-steering] |
| Codex `AGENTS.md` | 합산 32 KiB 기본 상한 | [codex-agents] |
| Cursor rule 권장 | 500줄 미만 | [cursor-rules] |
| Copilot 생성 instructions | 2쪽 이하 | [gh-ci] |
| 사용자의 기존 파일 | 3.2KB 30줄, 15.0KB 86줄, 17.7KB 124줄. 나누기 전 32.8KB, 149KB | 4.1절, 일화 |

### 5.5 권하는 뼈대

초안에서 바꾼 것은 결정 절의 이름 하나다. 나머지 권고는 각 절 안의 쓰는 형식과 `CLAUDE.md`의 import 옆 문장이다. 아래 각 절의 한 줄은 형식 예시다.

```markdown
# 상태

갱신: 2026-12-16

## 목표

이 project가 이루려는 것 한두 줄.

## 지금 상태

- 지금 되는 것, 알려진 문제.
- 진행 중: main에서 끝낸 부분, 남은 부분.

## 다음 할 일

- 우선순위 순으로 한 줄에 하나.
- 다음 회차 때: 조건이 있는 일.
- 남은 일. 막힘: 무엇을 기다리는지.

## 다음 할 일이 따르는 결정

- 결정. 한 줄 이유. `docs/adr/NNNN-slug.md`

## 최근 끝낸 일

- 2026-12-16 한 줄 요약 `abc1234`

## 자세한 문서

- `docs/경로.md`: 무엇이 있는지 한 줄.
```

`CLAUDE.md`의 import 옆에 둘 문장(예시, [5.1절](#51-이미-정한-결정에-생기는-문제)):

```markdown
@STATUS.md

`STATUS.md`는 갱신 날짜 기준의 기록이다. git log나 코드와 다르면 git log와 코드를 따르고, 다른 점을 말하고 `STATUS.md`를 고친다.
```

## 확인하지 못한 것

- progress file이나 상태 파일 자체의 성장, 낡은 다음 할 일, 결정 기록과의 중복을 잰 연구. 찾은 측정은 모두 instruction file이나 memory를 다뤘다.
- Xu와 Wu의 한 문장 처방이 code convention이 아닌 상태 기록의 충돌에도 효과가 있는지. 이 문서의 import 옆 문장은 그 처방을 옮긴 것이고 시험하지 않았다.
- Mehtiyev 외, Treude와 Baltes, Gloaguen 외, Lulla 외, Chatlatanagulchai 외, Liu 외의 본문. 초록만 읽었다.
- compaction 뒤에 `CLAUDE.md`가 import한 파일도 디스크에서 다시 읽히는지. 문서의 표는 project 루트 `CLAUDE.md`를 다시 읽는다고만 적는다.
- Claude Code의 git status snapshot이 최근 commit을 몇 개 담는지. 문서는 개수를 적지 않았고, 5개는 이 session에서 본 값이다.
- claude.ai chat이 folder 연결로 `STATUS.md`를 언제 읽는지. 이 조사의 범위 밖이고, 같은 폴더의 `anthropic-repo-access.md`가 다룬다.
- Copilot Memory의 만료 기간이 바뀐 경위. 지금 문서는 기본 90일이라고 적는다.
- Cursor 문서가 docs.grok.com으로 옮겨지고 제품 이름이 Grok Build가 된 경위.
- Cline Memory Bank 문서의 작성일이나 수정일. 페이지에 날짜가 없다.
- "걸린 결정"이 실제 독자에게 오독되는지. 판단은 이 문서의 추론이다.

## 참고 자료

모든 자료는 2026-12-16에 열었다.

### Anthropic

- [harness] Justin Young, "Effective harnesses for long-running agents", Anthropic Engineering, 2025-11-26.
- [qs-coding] anthropics/claude-quickstarts, `autonomous-coding/prompts/coding_prompt.md`, 이 경로를 마지막으로 바꾼 commit `930ad10`(2026-10-23) 기준.
- [harness2] "Harness design for long-running application development", Anthropic Engineering, 2026-03-24.
- [ccompiler] "Building a C compiler with a team of parallel Claudes", Anthropic Engineering, 2026-02-05.
- [ctxeng] "Effective context engineering for AI agents", Anthropic Engineering, 2025-09-29.
- [agentmem] Lance Martin, "The components of agent memory", Anthropic Engineering, 2026-11-06.
- [prompting] Claude API 문서, "Prompting best practices". 날짜 표시 없음.
- [memtool] Claude API 문서, "Memory tool". 날짜 표시 없음.
- [fable5] Claude API 문서, "Prompting Claude Fable 5". 날짜 표시 없음.
- [fable52] Claude API 문서, "Prompting Claude Fable 5.2". 날짜 표시 없음.
- [cc-memory] Claude Code 문서, "How Claude remembers your project". 날짜 표시 없음.
- [cc-best] Claude Code 문서, "Best practices for Claude Code". 날짜 표시 없음.
- [cc-context] Claude Code 문서, "Explore the context window". 날짜 표시 없음.
- [cc-settings] Claude Code 문서, settings reference의 `includeGitInstructions`. 날짜 표시 없음.
- [cc-projects] Claude Code 문서, "Let Claude coordinate ongoing work with Projects". 날짜 표시 없음.

### 다른 도구

- [cline-mb] Cline 문서, "Memory Bank". 날짜 표시 없음.
- [cline-cmd] Cline 문서, "Using Commands". 날짜 표시 없음.
- [kiro-steering] Kiro 문서, "Steering", 2026-12-15 수정.
- [kiro-specs] Kiro 문서, "Specs", 2026-12-15 수정.
- [kiro-specs-bp] Kiro 문서, "Best practices"(Specs).
- [kiro-memory] Kiro 문서, "Memory".
- [agentsmd] agents.md, "AGENTS.md". 날짜 표시 없음.
- [codex-agents] OpenAI Codex 문서, "Custom instructions with AGENTS.md". developers.openai.com/codex/guides/agents-md에서 넘어간 주소.
- [codex-mem] OpenAI 문서, "Memories".
- [execplans] Aaron Friel, "Using PLANS.md for multi-hour problem solving", OpenAI Cookbook, 2025-10-07, archived 표시.
- [gh-ci] GitHub 문서, "Adding repository custom instructions for GitHub Copilot".
- [gh-mem] GitHub 문서, "About GitHub Copilot Memory".
- [gh-blog] GitHub Blog, "Building an agentic memory system for GitHub Copilot", 2026-01-15, 2026-11-12 수정.
- [cursor-rules] Grok Build(옛 Cursor) 문서, "Rules". cursor.com/docs/context/rules에서 넘어간 주소.
- [cursor-plan] Grok Build(옛 Cursor) 문서, "Agents Window plan mode".
- [aider] Aider 문서, "Specifying coding conventions".

### 연구

- [xu] Xiaonan Xu, Wenjing Wu, "Stale Instruction Files Override the Code in Coding Agents: A One-Sentence Fix", arXiv:2610.30571v1, 2026-10-22. HTML 본문을 읽음.
- [mehtiyev] Tural Mehtiyev 외, "When Instruction Files Go Stale: Documentation Debt and Hidden Cost in Coding Agents", arXiv:2611.09802v1, 2026-11-06. 초록만 읽음.
- [treude] Christoph Treude, Sebastian Baltes, "Context Rot in AI-Assisted Software Development: Repurposing Documentation Consistency for AI Configuration Artifacts", arXiv:2606.09090v1, 2026-06-08. 초록만 읽음.
- [gloaguen] Thibaud Gloaguen 외, "Evaluating AGENTS.md: Are Repository-Level Context Files Helpful for Coding Agents?", arXiv:2602.11988v3, 2026-09-29. 초록만 읽음.
- [lulla] Jai Lal Lulla 외, "On the Impact of AGENTS.md Files on the Efficiency of AI Coding Agents", arXiv:2601.20404v2, 2026-03-30. 초록만 읽음.
- [agentreadme] Worawalan Chatlatanagulchai 외, "Agent READMEs: An Empirical Study of Context Files for Agentic Coding", arXiv:2511.12884v2, 2026-08-09. 초록만 읽음.
- [lost] Nelson F. Liu 외, "Lost in the Middle: How Language Models Use Long Contexts", TACL 2023, arXiv:2307.03172v3. 초록만 읽음.

[harness]: https://www.anthropic.com/research/effective-harnesses-for-long-running-agents
[qs-coding]: https://github.com/anthropics/claude-quickstarts/blob/930ad10bb2e21a9ef97fe1a88d2037e18a24465c/autonomous-coding/prompts/coding_prompt.md
[harness2]: https://www.anthropic.com/research/harness-design-long-running-apps
[ccompiler]: https://www.anthropic.com/research/building-c-compiler
[ctxeng]: https://www.anthropic.com/research/effective-context-engineering-for-ai-agents
[agentmem]: https://www.anthropic.com/research/components-of-agent-memory
[prompting]: https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices
[memtool]: https://platform.claude.com/docs/en/agents-and-tools/tool-use/memory-tool
[fable5]: https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5
[fable52]: https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2
[cc-memory]: https://code.claude.com/docs/en/memory
[cc-best]: https://code.claude.com/docs/en/best-practices
[cc-context]: https://code.claude.com/docs/en/context-window
[cc-settings]: https://code.claude.com/docs/en/settings-reference#includegitinstructions
[cc-projects]: https://code.claude.com/docs/en/claude-projects
[cline-mb]: https://docs.cline.bot/prompting/cline-memory-bank
[cline-cmd]: https://docs.cline.bot/core-workflows/using-commands
[kiro-steering]: https://kiro.dev/docs/steering/
[kiro-specs]: https://kiro.dev/docs/specs/
[kiro-specs-bp]: https://kiro.dev/docs/specs/best-practices/
[kiro-memory]: https://kiro.dev/docs/memory/
[agentsmd]: https://agents.md/
[codex-agents]: https://learn.chatgpt.com/docs/agent-configuration/agents-md
[codex-mem]: https://learn.chatgpt.com/docs/customization/memories
[execplans]: https://developers.openai.com/cookbook/articles/codex_exec_plans
[gh-ci]: https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/add-custom-instructions/add-repository-instructions
[gh-mem]: https://docs.github.com/en/copilot/concepts/prompting-and-context/copilot-memory
[gh-blog]: https://github.blog/ai-and-ml/github-copilot/building-an-agentic-memory-system-for-github-copilot/
[cursor-rules]: https://docs.grok.com/build/agents-window/rules
[cursor-plan]: https://docs.grok.com/build/agents-window/agent/plan-mode
[aider]: https://aider.chat/docs/usage/conventions.html
[xu]: https://arxiv.org/abs/2610.30571
[mehtiyev]: https://arxiv.org/abs/2611.09802
[treude]: https://arxiv.org/abs/2606.09090
[gloaguen]: https://arxiv.org/abs/2602.11988
[lulla]: https://arxiv.org/abs/2601.20404
[agentreadme]: https://arxiv.org/abs/2511.12884
[lost]: https://arxiv.org/abs/2307.03172
