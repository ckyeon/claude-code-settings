# Claude surface마다 사용자 설정이 닿는 길 조사

조사일은 2026-12-18이다. 아래 사실은 모두 이날 직접 연 공식 문서에서 가져왔다. code.claude.com 문서는 `.md`로 받아 읽었고, 페이지에 수정 날짜가 없어 연 날짜만 적었다. support.claude.com 문서와 claude.com 글은 페이지에 적힌 수정일이나 게시일을 참고 자료에 함께 적었다. 열지 못했거나 문서가 말하지 않는 것은 "확인하지 못한 것"에 모았다.

조사 질문은 이 repo가 `~/.claude/`에 symlink로 거는 사용자 설정(`user/shared/CLAUDE.md`, `user/shared/rules/*.md`, `user/shared/skills/`, `user/shared/settings.json`의 hook 등)이 기기 밖의 surface에 닿는지, 닿지 않으면 어떤 길로 넣을 수 있는지다. 기다리는 결정은 세 가지다.

- 각 surface와 역할이 무엇을 읽는지
- 어느 전달 경로가 실제로 동작하는지. 후보는 cloud environment의 setup script가 이 public repo에서 파일을 받아 `~/.claude/CLAUDE.md`를 쓰는 방법이다
- repo의 이름이나 구조를 바꿀지

이 문서는 [이전 조사][prev](2026-12-16)를 바탕으로 한다. 이전 조사가 정리한 것은 그 문서를 가리키고, 이번 결정에 걸리는 것은 다시 열어 확인했다. 두 조사의 차이는 9절에 적었다.

근거 수준은 다음 네 가지로 적는다.

- **1차**: 주장한 당사자의 공식 문서를 직접 열어 확인했다.
- **2차**: 다른 사람이 옮긴 글로만 확인했다. 이 문서에는 2차 근거를 쓰지 않았다. 검색 결과의 요약문은 어디를 열지 고르는 데만 썼다.
- **일화**: 측정 없이 개인이 보고한 경험이다. 이 문서에는 없다.
- **추론**: 이 문서를 쓰면서 자료를 근거로 내린 판단이다. 자료가 직접 말하지는 않는다. 추론에는 그것이 기대는 문장을 함께 적었다.

용어는 다음처럼 쓴다. 앞의 둘은 `GLOSSARY.md`의 정의를 따른다.

- **surface**: 사용자가 Claude를 쓰는 곳 가운데 설정이 따로 적용되는 단위다. 기기의 Claude Code, claude.ai의 대화, Project, Claude Duet이 각각 하나다.
- **역할**: Project 하나 안에서 Claude 세션이 맡는 일이다. coordinator와 thread가 있다.
- **Project**: claude.ai/code, desktop app의 Code tab, mobile app에서 쓰는 새 방식의 project다. 대화 하나에서 Claude가 일을 thread로 나눠 돌린다. 이전 조사는 "새 project(beta)"라고 불렀다.
- **classic project**: claude.ai chat과 Cowork의 예전 project다. 대화와 참고 파일을 묶을 뿐 thread가 없다.
- **coordinator**: Project 대화에서 Claude가 맡는 역할이다. 문서 원문은 "Project coordinator"다.
- **cloud thread**: cloud에서 도는 Project의 thread다.
- **로컬 thread**: Remote Control로 사용자의 컴퓨터에서 도는 Project의 thread다.
- **cloud session**: cloud에서 도는 Claude Code session이다. Project 밖에서 사용자가 직접 시작한 것은 "독립 cloud session"이라고 부른다.
- **environment**: cloud session이 도는 cloud environment다. network 접근, 환경 변수, setup script를 정한다.
- **setup script**: environment에 붙여 두는 Bash script다. cloud session이 시작할 때 Claude Code보다 먼저 돈다.
- **unified Claude**: chat과 Cowork를 한 대화로 합친 claude.ai 화면이다.
- **account skill, account plugin**: claude.ai 계정에 켜 둔 skill과 plugin이다. Claude Code 문서는 이것들이 내려받아진 것을 "synced"라고 부른다.

## 질문별 결론

1. **coordinator와 thread**: cloud thread가 Claude Code session이라는 것은 Claude Code 문서에서 두 문장을 이어야 나온다. Projects 문서는 "Each one is a cloud session"이라고 하고, cloud 문서는 "A cloud session is a Claude Code session that runs on cloud infrastructure."라고 한다. 이것을 한 문장으로 적은 곳은 Projects 출시 글이다. "each thread is a Claude Code cloud session"이라고 쓴다. 로컬 thread는 Projects 문서가 직접 "a Claude Code session in a folder on your computer"라고 적는다. coordinator는 "one long-running session where Claude acts as the Project coordinator"라고만 적혀 있고, Claude Code session인지, 어디서 도는지, environment와 setup script를 쓰는지, repo의 `CLAUDE.md`, connector, skill을 읽는지는 어느 문서에도 없다. 문서가 coordinator에 닿는다고 적은 것은 project instructions와 project memory 둘뿐이다. 로컬 thread는 그 컴퓨터의 Claude Code 설정(hook, permission rule, MCP server 포함)을 쓰고, project instructions는 받지만 memory 파일은 읽지 않는다.
2. **제품 관계**: Claude Code 문서가 Claude Code라고 적는 것은 CLI, IDE, desktop app의 Code tab, claude.ai/code(Claude Code on the web), cloud session, Remote Control, Project의 thread다. claude.ai 쪽 문서가 다루는 것은 chat, Cowork, 둘을 합친 unified Claude, classic project, Claude Duet이다. Project는 Claude Code 문서에 있지만 support 문서는 "in chat, Cowork, and Claude Code"에 배포한다고 적고, Team과 Enterprise에서 켜려면 "Cloud sessions", "Chat and Cowork unified", "Project coordinator" 세 설정이 모두 필요하다. 그러므로 Project는 두 쪽에 걸친 제품이고, thread는 Claude Code이며 coordinator는 문서상 미정이다. "Chat and Cowork unified"는 chat과 Cowork를 입구 하나로 합친 unified Claude를 조직에서 켜는 설정이다.
3. **surface마다 읽는 것**: 기기의 `~/.claude/` 아래 파일(`CLAUDE.md`, rules, skills, agents, commands, `settings.json`)과 `claude mcp add`로 넣은 MCP server를 읽는 것은 기기의 Claude Code와 로컬 thread뿐이다. 독립 cloud session, cloud thread, claude.ai chat은 기기의 `~/.claude/`를 읽지 않는다고 문서가 각각 적는다. Duet은 내 컴퓨터의 파일 가운데 첨부한 것과 Mac app에 허용한 folder만 읽는다고 적는다. 이 넷이 함께 받는 것은 claude.ai 계정의 connector, account skill, account plugin이다. claude.ai의 Instructions for Claude가 cloud session, thread, coordinator, Duet에 닿는지는 어느 문서에도 없다. 자세한 표는 3절에 있다.
4. **cloud session에 사용자 설정을 넣는 길**: cloud session 전반에 닿는 길로 문서가 직접 적은 것은 다섯이다. setup script로 `~/.claude/CLAUDE.md` 쓰기, account skill, account plugin, connector, repo에 commit하기다. setup script로 쓴다고 문서가 적은 파일은 `~/.claude/CLAUDE.md` 하나이고, 같은 방법으로 쓴 `rules/`, `skills/`, `agents/`, `settings.json`을 읽는지는 문서에 없다. 이와 별도로 Project에는 project instructions(16,000자)가 있다. coordinator와 새 thread에 함께 닿는 길 가운데 사용자가 직접 쓰는 것은 이것뿐이다. server-managed settings의 `claudeMd`와 self-hosted environment는 Team과 Enterprise 전용이다. 이 길들을 읽거나 쓰는 CLI나 API는 문서에서 찾지 못했다. 모두 claude.ai 웹 화면에서 고치고, plugin만 GitHub repo를 marketplace로 붙이면 source에서 저절로 갱신된다.
5. **setup script**: environment 대화상자에서 고치며, 파일로 올리면 64 KB까지다. root로 돌고 Claude Code보다 먼저 돈다. 처음 실행 뒤 filesystem snapshot으로 cache되어, script나 허용 host가 바뀌거나 약 이틀 뒤 cache가 만료될 때만 다시 돈다. 5분 안에 끝나야 cache된다. 기본 network 수준 **Limited**의 허용 목록에 `github.com`, `raw.githubusercontent.com`, `codeload.github.com`이 있다. `raw.githubusercontent.com`으로 public repo의 파일을 받는 것은 문서가 직접 된다고 적는다. 반면 session에 붙지 않은 repo는 public이어도 archive나 `codeload.github.com` 요청이 403을 받는다고 적고, 붙지 않은 public repo의 `git clone`이 되는지는 적지 않는다. Project가 environment를 고르지 않으면 어느 environment에서 도는지가 문서마다 다르게 읽히므로, setup script를 쓰려면 Project 설정에서 environment를 직접 골라야 한다. cloud VM에 따로 내는 요금은 없다.
6. **Claude Duet**: claude.ai 계정 위에서 도는 별도 app이다. iOS, Android, Mac app과 claude.ai/duet이 있고 자기 cloud computer에서 일한다. 계정의 memory, skill, plugin, connector를 함께 쓰며, connector를 한쪽에서 끄면 양쪽에서 꺼진다. 자기 설정으로 "Rules and instructions"가 있다. 내 컴퓨터의 파일은 첨부한 것과 Mac app에 허용한 folder만 읽고, Mac app은 숨김 파일과 source code folder를 넣지 못하게 한다. 그러므로 `~/.claude/`는 Duet이 읽는 범위 밖이다(추론). Duet은 Claude Code session을 시작하거나 Project에 글을 올릴 수 있지만, Duet 자신이 Claude Code라는 문서는 없다.

## 1. Project의 coordinator와 thread

### 1.1 구조

Projects 문서는 Project를 대화 하나와 그 대화가 띄우는 thread로 설명한다([Projects 문서][cc-projects], 1차).

> **The project conversation**: one long-running session where Claude acts as the Project coordinator. In that role, Claude takes what you send, decides what becomes a thread, and keeps track of every thread it started. It sees what threads report back, not every step they take.

> **Threads**: the workers. Each is a separate session with its own context window that does one piece of work and reports back to the conversation when it finishes.

조직 설정 절은 coordinator를 역할이라고 부른다. 원문은 "Project coordinator is the role Claude takes in a project."다.

### 1.2 cloud thread는 Claude Code session인가

Claude Code 문서 안에서는 두 문장을 이어야 한다.

- Projects 문서: "Each one is a cloud session unless you let Claude run it on your computer."([Projects 문서][cc-projects], 1차). 같은 문서의 "How projects relate" 절도 "every thread is a cloud session unless you let Claude run it on your machine."이라고 적는다.
- cloud 문서: "A cloud session is a Claude Code session that runs on cloud infrastructure."([cloud 문서][cc-web], 1차)

claude.com의 Projects 출시 글(2026-09-17)은 한 문장으로 적는다([Projects 출시 글][cb-projects], 1차).

> Under the hood, each thread is a Claude Code cloud session working on its own branch and copy of the repo.

> Projects can run several threads at once, and each one is a full Claude Code session.

사용자가 찾던 "thread가 Claude Code"라는 말이 공식 문서에 그대로 있는 곳은 이 출시 글이다. Claude Code 문서 자체는 위 두 문장의 연결로만 말한다.

### 1.3 cloud thread가 시작할 때 받는 것

Projects 문서의 목록은 이렇다([Projects 문서][cc-projects], 1차).

> * The project's repositories and files, plus its instructions and memory
> * The `CLAUDE.md` in each of the project's repositories, but not the repositories' `.mcp.json` servers or `.claude/settings.json` hooks, permission rules, and `env`
> * The connectors on your claude.ai account that its environment's network access allows
> * A cloud environment that sets its network access, environment variables, network secrets, and installed tools

이어서 "Cloud threads don't pick up anything from the Claude Code setup on your own machine."라고 적는다. repo에서 무엇을 읽는지는 같은 문서의 표가 정한다.

| repo 안의 것 | cloud thread에서 |
|---|---|
| repo root의 `CLAUDE.md`, `.claude/CLAUDE.md`, `.claude/rules/` | 시작 때 모든 repo에서 읽는다. path-specific rule은 시작 때 읽지 않는다 |
| `.claude/` 아래 skill, agent, command | 모든 repo에서 읽는다. 2026-10-01 전에 시작한 thread, self-hosted environment 등은 예외다 |
| `.mcp.json`의 MCP server | 읽지 않는다. claude.ai connector를 쓰라고 한다 |
| `.claude/settings.json`의 permission rule, hook, `env` | 적용하지 않는다 |

setup script도 thread에서 돈다. "Every new cloud thread starts in the project's cloud environment. The environment sets which domains threads can reach, which environment variables they have, which network secrets are added to their requests, and what the setup script installs before Claude starts."라고 적고, 문제 해결 표는 "Setup script failed"에 "Fix the script in the environment, then ask Claude in the project conversation to run the task in a new thread, so the script runs again"이라고 답한다.

### 1.4 coordinator가 받는 것

문서가 coordinator에 닿는다고 적은 것은 둘이다([Projects 문서][cc-projects], 1차).

- **project instructions**: "Text sent to each new thread and to Claude in the project conversation, up to 16,000 characters."
- **project memory**: "the conversation works from recent messages, recent threads, and project memory rather than its full history." 기록도 한다. "Ask Claude in the project conversation or any cloud thread to remember a requirement, a decision, or a pitfall, or to forget one."

coordinator가 할 수 있다고 문서가 적은 일은 thread를 시작하고 추적하는 것, repo를 Project에 더하는 것("ask Claude in the conversation to add a repository to the project"), instructions를 고치는 것("or ask Claude to change the instructions"), 예약 작업을 만드는 것이다. 모델은 **Project settings > General**의 **Coordinator**에서 따로 고른다.

문서에 없는 것은 다음과 같다.

- coordinator가 Claude Code session인지. 출시 글은 thread는 "full Claude Code session"이라고 하면서 coordinator는 "coordinator chat"이라고만 부른다([Projects 출시 글][cb-projects], 1차).
- coordinator가 어디서 도는지, environment와 setup script를 쓰는지
- coordinator가 repo의 `CLAUDE.md`, connector, account skill, account plugin, Instructions for Claude를 읽는지

coordinator의 위치를 짐작하게 하는 문장은 있다. Team과 Enterprise에서 Project를 켜려면 "**Cloud sessions**, **Chat and Cowork unified**, and **Project coordinator**"를 차례로 켜야 하고, custom role에는 Chat 쪽의 "**Chat**, **Code execution and file creation**, **Chat and Cowork unified**, and **Projects**"와 Claude Code 쪽의 "**Claude Code** and **Claude Code cloud sessions**"가 모두 필요하다. Enterprise의 Standard와 Chat seat에는 "Your seat doesn't include Claude Code, so the Code tab isn't available to you."라면서도 claude.ai에서 Projects를 쓸 수 있다고 적는다. 이 문장들로 보면 coordinator는 unified Claude 쪽 기반에서 돌고 thread만 Claude Code로 도는 구성일 수 있다(추론). 문서가 직접 말하지 않으므로 설계 결정의 근거로 쓰기는 약하다.

### 1.5 로컬 thread

Projects 문서는 로컬 thread를 직접 Claude Code session이라고 적는다([Projects 문서][cc-projects], 1차).

> That thread is a Claude Code session in a folder on your computer, connected through Remote Control.

cloud thread와 다른 점은 셋이다.

> * Works with the files, tools, MCP servers, and Claude Code settings on that machine, including its hooks and permission rules, instead of the project's cloud environment
> * Starts with the project's instructions, but not with its memory files loaded
> * Runs only while that computer is awake with Remote Control turned on

그 컴퓨터에 Claude Code v2.1.302 이상이 있어야 하고, desktop app의 Remote Control 설정이나 terminal의 `claude remote-control`로 folder를 연결한다. thread는 가능하면 auto mode로 돈다. 다른 mode로 돌리려면 `claude remote-control`에 `--settings`로 `disableAutoMode`를 준 파일을 넘긴다. Remote Control 문서는 "Remote Control is a Claude Code feature."라고 적는다([Remote Control 문서][cc-rc], 1차).

로컬 thread가 `~/.claude/CLAUDE.md`와 `~/.claude/rules/`를 읽는다는 문장은 Projects 문서에 따로 없다. 그러나 로컬 thread가 그 컴퓨터의 Claude Code session이고 "Claude Code settings on that machine"을 쓴다고 적으며, memory 문서는 `~/.claude/CLAUDE.md`를 "Personal preferences for all projects"로, `~/.claude/rules/`를 "apply to every project on your machine"으로 적는다([memory 문서][cc-memory], 1차). 그러므로 로컬 thread는 기기의 Claude Code와 같은 사용자 설정을 읽는다(추론).

## 2. 제품 사이의 관계

| 이름 | 문서가 적는 정체 | Claude Code인가 | 근거 |
|---|---|---|---|
| Claude Code CLI, IDE extension | Claude Code | 그렇다 | [platforms 문서][cc-platforms] |
| desktop app의 Code tab | "In the Claude Desktop app, Claude Code is the **Code** tab. The app also has chat and Cowork" | Code tab만 그렇다 | [desktop 문서][cc-desktop] |
| claude.ai/code | "**Browser**: claude.ai/code, also called Claude Code on the web" | 그렇다 | [cloud 문서][cc-web] |
| cloud session | "A cloud session is a Claude Code session that runs on cloud infrastructure." | 그렇다 | [cloud 문서][cc-web] |
| Remote Control | "Remote Control is a Claude Code feature." | 그렇다 | [Remote Control 문서][cc-rc] |
| Project의 thread | "each thread is a Claude Code cloud session" | 그렇다 | [Projects 출시 글][cb-projects] |
| Project의 coordinator | "one long-running session where Claude acts as the Project coordinator" | 문서에 없음 | [Projects 문서][cc-projects] |
| claude.ai chat | claude.ai의 대화 화면. web, desktop, mobile | 아니다 | [unified 안내][sc-unified] |
| Cowork | 더 긴 agentic 작업. unified Claude에서는 모든 대화에서 쓴다 | 화면은 claude.ai 쪽이다. 내부에서 Claude Code가 돈다는 문장이 Claude Code 문서에 있다 | [Cowork 문서][cd-cowork], [plugin loading 문서][cc-plugins-loading] |
| unified Claude | "Cowork and chat are merged into a single entry point" | 아니다 | [unified 안내][sc-unified] |
| classic project | "the earlier kind of project in claude.ai chat and Cowork" | 아니다 | [Projects 문서][cc-projects] |
| Claude Duet | "Claude Duet is its own app, and it uses the same memory, skills, and plugins as your Claude account." | 문서에 없음 | [Duet 제품 페이지][cp-duet] |

몇 가지를 원문으로 남긴다.

- Cowork 안의 Claude Code: plugin loading 문서는 synced plugin이 "**Cowork**: Claude Code downloads them into the session's own environment when the session starts"라고 적고, settings 문서는 "In a Cowork session that runs on your machine in the Claude Desktop app, Claude Code doesn't fetch server-managed settings"라고 적는다([plugin loading 문서][cc-plugins-loading], [settings 문서][cc-settings], 1차). 그러나 Cowork 문서는 "Cowork loads the ones enabled for your claude.ai account, synced at session start, and doesn't read the Claude Code CLI's `~/.claude` directory on your machine."이라고 적는다([Cowork 문서][cd-cowork], 1차). Cowork가 Claude Code를 엔진으로 쓰더라도 사용자 설정은 기기에서 가져오지 않는다.
- Project의 배포 범위: support 문서는 "The new version of projects is rolling out in beta on Pro, Max, and Ultra plans in chat, Cowork, and Claude Code."라고 적는다([What are projects][sc-projects], 1차, 수정 2026-12-09). Claude Code 문서는 "projects are available at claude.ai/code, in the desktop app, and in the Claude mobile app. They aren't available in the terminal CLI, the VS Code extension, or the JetBrains plugin."이라고 적는다([Projects 문서][cc-projects], 1차).
- "Chat and Cowork unified"는 조직 설정 이름이다. unified 안내는 "On Team and Enterprise plans, it's available where Chat and Cowork unified is turned on."이라고 적는다([unified 안내][sc-unified], 1차, 수정 2026-12-15). Pro, Max, Ultra에서는 단계적으로 배포되며, 받은 뒤에는 따로 쓰던 Chat과 Cowork로 돌아갈 수 없다.
- plugin 문서의 surface 구분: "Chat and Cowork read plugins from your claude.ai account, and Claude Code reads them from the machine it runs on." 같은 문서는 Claude Code 열을 "the terminal, the IDE extensions, and the desktop app's Code tab"으로 정의한다([plugin 지원 표][cd-plugins-platform], 1차). cloud session은 이 표의 열에 따로 없다.

## 3. surface마다 읽는 것

### 3.1 표

칸의 기호는 아래 3.2절의 근거 번호다. "읽음(추론)"은 근거 문장을 이어서 내린 판단이다. "해당 없음"은 그 surface에 그 개념이 없다는 뜻이다.

| 항목 | 기기의 Claude Code | 독립 cloud session | cloud thread | coordinator | 로컬 thread | claude.ai chat(unified) | Claude Duet |
|---|---|---|---|---|---|---|---|
| `~/.claude/CLAUDE.md` | 읽음 E1 | 기기 파일은 읽지 않음 E4. setup script로 쓰면 읽음 E5 | 기기 파일은 읽지 않음 E12. setup script로 쓰면 읽음(추론) E5, E13 | 문서에 없음 | 읽음(추론) E1, E14 | 읽지 않음 E20 | 읽지 않음(추론) E27, E28 |
| `~/.claude/rules/` | 읽음 E2 | 문서에 없음. 기기에 있으므로 읽지 않음(추론) E4, E6 | 읽지 않음 E12 | 문서에 없음 | 읽음(추론) E2, E14 | 읽지 않음 E20 | 읽지 않음(추론) E27, E28 |
| `~/.claude/skills/` | 읽음 E3 | 읽지 않음 E6 | 읽지 않음 E12 | 문서에 없음 | 읽음 E14 | 읽지 않음 E20 | 읽지 않음(추론) E27, E28 |
| `~/.claude/agents/`, `commands/` | 읽음 E3 | 읽지 않음 E6 | 읽지 않음 E12 | 문서에 없음 | 읽음 E14 | 읽지 않음 E20 | 읽지 않음(추론) E27, E28 |
| 사용자 `settings.json`(hook, permission, `env`, `enabledPlugins`) | 읽음 E7 | 읽지 않음 E8 | 읽지 않음 E12 | 문서에 없음 | 읽음 E14 | 읽지 않음 E20 | 문서에 없음 |
| 기기에 설치한 plugin | 읽음 E7 | 읽지 않음 E9 | 읽지 않음 E12 | 문서에 없음 | 읽음 E14 | 읽지 않음 E21 | 문서에 없음 |
| `claude mcp add`의 local, user scope MCP server | 읽음 E10 | 읽지 않음 E10 | 읽지 않음 E12 | 문서에 없음 | 읽음 E14 | 읽지 않음(추론) E20, E22 | 문서에 없음 |
| claude.ai connector | 읽음 E11 | 읽음 E11 | 읽음. environment의 network가 허용하는 것 E15 | 문서에 없음 | 읽음(추론) E11, E14 | 읽음 E23 | 읽음 E26 |
| account skill | 로그인하면 읽음 E16 | 읽음 E16 | 읽음 E15 | 문서에 없음 | 로그인하면 읽음(추론) E14, E16 | 읽음 E20 | 읽음 E26 |
| account plugin | 로그인하면 읽음 E17 | 읽음 E17 | 읽음 E15, E17 | 문서에 없음 | 로그인하면 읽음(추론) E14, E17 | 읽음. 일부 구성 요소만 E21 | 읽음 E26 |
| Instructions for Claude(claude.ai 개인 설정) | 문서에 없음 | 문서에 없음 | 문서에 없음 | 문서에 없음 | 문서에 없음 | 읽음 E24 | 문서에 없음. Duet은 자기 "Rules and instructions"가 있음 E29 |
| project instructions | 해당 없음 | 해당 없음 | 읽음 E18 | 읽음 E18 | 읽음 E14 | classic project 안에서만 E25 | 해당 없음. Project에 글을 올릴 수는 있음 E30 |
| project memory | 해당 없음 | 해당 없음 | 읽음. `MEMORY.md` E19 | 읽음 E19 | 읽지 않음 E14 | 해당 없음 | 문서에 없음 |
| claude.ai 계정 memory | 문서에 없음 | 문서에 없음 | 문서에 없음 | 문서에 없음 | 문서에 없음 | 읽음 E23 | 읽음 E26 |
| repo의 `CLAUDE.md`, `.claude/rules/` | 읽음 E1, E2 | 읽음 E31 | 읽음 E13 | 문서에 없음 | 읽음 E14 | 해당 없음 | 해당 없음 |

claude.ai 계정 memory와 project memory는 다르다. Projects 문서는 "If memory is off in your claude.ai settings, Claude can't read or save project memory."라고 적어 둘을 한 설정으로 묶지만, project memory는 Project의 파일이고 계정 memory는 chat에서 쌓인 것이다([Projects 문서][cc-projects], [unified 안내][sc-unified], 1차).

### 3.2 근거 원문

기기의 Claude Code:

- **E1** [memory 문서][cc-memory]: user instructions 행은 "`~/.claude/CLAUDE.md` ... Personal preferences for all projects"다.
- **E2** [memory 문서][cc-memory]: "Personal rules in `~/.claude/rules/` apply to every project on your machine."
- **E3** [skills 문서][cc-skills]: personal skill 행은 "`~/.claude/skills/<skill-name>/SKILL.md` | All your projects on this machine, but not Cowork or cloud sessions"다. agents와 commands는 [`.claude` 디렉터리 문서][cc-claude-dir]가 "Where Claude Code reads CLAUDE.md, settings.json, hooks, skills, commands, subagents, workflows, rules, and auto memory"라고 적는다.
- **E7** [settings 문서][cc-settings]: "**`~/.claude/settings.json`**: every project on your machine, and nothing on your teammate's or in the cloud session". plugin user scope는 "the plugin is enabled for you in every project on this machine. The entry goes in `enabledPlugins` in `~/.claude/settings.json`."([plugin 설치 문서][cc-plugins-install])

독립 cloud session([cloud environment 문서][cc-cloud-env]의 "What carries over from your setup" 표):

- **E4** "Your user `~/.claude/CLAUDE.md` | No | Lives on your machine, not in the repo."
- **E5** "add a setup script that writes `~/.claude/CLAUDE.md` for preferences you'd rather not put in a shared repository. Claude Code loads that file as user instructions in the session." 확인 방법도 적는다. "Run `/context` in your next cloud session and confirm `/root/.claude/CLAUDE.md` appears under **Memory files**."
- **E6** "Your user `~/.claude/skills/`, `~/.claude/agents/`, `~/.claude/commands/` | No | Live on your machine, not in the repo. Commit them to the repo's `.claude/` directory instead."
- **E8** [settings 문서][cc-settings]: "**User and project local settings** (`~/.claude/settings.json` and `.claude/settings.local.json`): your copies aren't read in the cloud environment." 이 표는 `~/.claude/rules/`를 따로 다루지 않는다.
- **E9** "Plugins enabled only in your user settings | No | User-scoped `enabledPlugins` lives in `~/.claude/settings.json` on your machine."
- **E10** "MCP servers you added with `claude mcp add` at the default local scope or the user scope | No | At those scopes, the command writes to `~/.claude.json` on your machine."
- **E11** [MCP 문서][cc-mcp]: terminal 등은 "Claude Code fetches them from claude.ai", cloud session은 "The cloud host passes them in", desktop app의 local session은 "The desktop app delivers them in-process"다.
- **E31** "Your repo's `CLAUDE.md` | Yes | Part of the clone", "Your repo's `.claude/rules/` | Yes | Part of the clone"

cloud thread와 coordinator([Projects 문서][cc-projects]):

- **E12** "Cloud threads don't pick up anything from the Claude Code setup on your own machine." 또 "Cloud threads don't have the skills, MCP servers, plugins, and tools installed only on your machine."
- **E13** 1.3절의 repo 표와 setup script 문장. thread가 setup script로 쓴 `~/.claude/CLAUDE.md`를 읽는다는 문장은 없다. thread가 cloud session이고(1.2절), cloud session은 그 파일을 읽으며(E5), Projects 문서가 thread에서 빠진다고 적은 것은 repo의 `.mcp.json`과 `settings.json` 항목뿐이다. 그래서 추론이다.
- **E15** "Skills: enable them for your claude.ai account, and cloud threads load the skills you enable there", "Plugins: enable them for your claude.ai account at claude.ai/customize/plugins, and the cloud threads that Claude starts load them.", "MCP servers: cloud threads get their MCP tools from the connectors on your claude.ai account"
- **E18** "Text sent to each new thread and to Claude in the project conversation, up to 16,000 characters."
- **E19** "Every cloud thread reads the index file `MEMORY.md` when it starts and opens the other files when it needs them", "the conversation works from recent messages, recent threads, and project memory rather than its full history."

로컬 thread:

- **E14** [Projects 문서][cc-projects]: "Works with the files, tools, MCP servers, and Claude Code settings on that machine, including its hooks and permission rules", "Starts with the project's instructions, but not with its memory files loaded"

claude.ai 계정 쪽:

- **E16** [skills 문서][cc-skills]: claude.ai account 행은 "Cowork sessions, cloud sessions, and terminal sessions where you sign in with that account."다. terminal에서는 v2.1.273 이상이고 `/login`으로 claude.ai 계정에 로그인해야 한다.
- **E17** [plugin loading 문서][cc-plugins-loading]: "Synced plugins load in Cowork sessions, cloud sessions, and terminal sessions where you sign in with your claude.ai account", "**Cloud sessions**: they download when you start a session or Claude starts a thread in your project."

claude.ai chat:

- **E20** [Cowork 문서][cd-cowork]: "Cowork loads the ones enabled for your claude.ai account, synced at session start, and doesn't read the Claude Code CLI's `~/.claude` directory on your machine." 이 문서는 unified Claude, 곧 chat과 Cowork를 합친 대화를 다룬다.
- **E21** [plugin 지원 표][cd-plugins-platform]: "Chat and Cowork read plugins from your claude.ai account". chat에서 hook과 agent는 "Ignored, except in a conversation with the unified Claude experience"이고 local MCP server는 "Ignored"다.
- **E22** [이전 조사][prev] 6.2절이 인용한 support 문서: "Local MCP servers configured in Claude Desktop via claude_desktop_config.json ... aren't available in claude.ai or in Cowork sessions that run in the cloud". 이번에 다시 열지 않았다. `claude mcp add`의 설정 파일은 `~/.claude.json`이고 E20이 다루는 `~/.claude` 디렉터리 밖이므로 chat이 읽는지는 문서에 직접 없다.
- **E23** [unified 안내][sc-unified]: "Apps you've connected to Claude ... work while Claude carries out a task", "**Memory**: Claude uses what it remembers from your chats in the tasks it works on for you."
- **E24** [개인화 안내][sc-personal]: "Any instructions you add here will be applied to all of your conversations with Claude." 여기서 "conversations"가 Claude Code session이나 Project 대화까지 포함하는지는 적지 않는다.
- **E25** [개인화 안내][sc-personal]: project instructions는 "These instructions only apply to chats within that project."

Claude Duet:

- **E26** [Duet 시작 안내][sc-duet]: "Claude Duet runs on your Claude account, so the memory, skills, and connectors you've set up in Claude are there from your first message." 제품 페이지는 "Claude Duet uses memory, skills, and plugins from your Claude account"라고 적는다([Duet 제품 페이지][cp-duet]).
- **E27** [Duet 시작 안내][sc-duet]: "It can't see the files on your computer, except files you attach, drop in, or open with the Mac app. The Mac app can also use apps and read folders you allow."
- **E28** [Duet Mac 안내][sc-duet-mac]: "You can add your home folder, except its Library and hidden files. You can't add system or source code folders." `~/.claude`는 점으로 시작하는 숨김 디렉터리이므로 home folder를 더해도 빠진다(추론).
- **E29** [Duet 시작 안내][sc-duet]: "To change a rule, tell Claude Duet or go to Settings > Rules or Rules and instructions."
- **E30** [Duet 시작 안내][sc-duet]: "Claude Duet can work with your projects, Claude Code sessions, and Cowork tasks. For example, you can ask it to start a Claude Code session or to post an update in a project. ... It can't message classic projects."

## 4. cloud session에 사용자 설정을 넣는 길

### 4.1 한눈에 보기

| 길 | 닿는 surface와 역할 | 고치는 곳 | CLI나 API | 제약 | 수준 |
|---|---|---|---|---|---|
| setup script가 `~/.claude/CLAUDE.md`를 씀 | 그 environment의 독립 cloud session. 그 environment를 고른 Project의 cloud thread | environment 대화상자(claude.ai/code, desktop app). 파일 올리기 64 KB | 찾지 못함. `/remote-env`는 고르기만 함 | personal environment에 둔다. cache 때문에 갱신이 늦다(5절) | 1차, thread는 추론 |
| setup script가 `rules/`, `skills/`, `agents/`, `settings.json`을 씀 | 문서에 없음 | 같음 | 같음 | 읽는다는 문서가 없다 | 문서에 없음 |
| project instructions | coordinator와 새 thread 전부(cloud와 로컬) | Project settings > General. 또는 coordinator에게 고치라고 말함 | 찾지 못함 | 16,000자. Project마다 따로. 실행 중인 thread에는 닿지 않음 | 1차 |
| project memory | coordinator와 cloud thread | Claude에게 기억하라고 말하면 Claude가 쓴다. 사용자는 Project settings > Memory에서 파일을 읽고, `MEMORY.md` 밖의 파일을 지운다 | 찾지 못함 | 사용자가 파일을 직접 고치는 길은 문서에 없음 | 1차 |
| account skill | cloud session, cloud thread, chat, Duet, 로그인한 terminal | claude.ai/customize/skills | Claude Code는 내려받기만 함 | 필요할 때 읽히는 skill이라 항상 읽히는 지시로는 맞지 않음 | 1차 |
| account plugin(GitHub repo를 marketplace로) | cloud session, cloud thread, chat과 Cowork(일부 구성 요소), Duet, 로그인한 terminal | claude.ai/customize/plugins의 Add marketplace 또는 Upload plugin | 찾지 못함. source에서 저절로 갱신 | plugin root의 `CLAUDE.md`는 읽지 않음 | 1차 |
| claude.ai connector | cloud session, cloud thread, chat, Duet, 기기의 Claude Code | claude.ai/customize/connectors | 찾지 못함 | remote MCP만. stdio server는 안 됨 | 1차 |
| repo에 commit | 그 repo를 쓰는 session과 thread | git | git | repo마다 따로. thread는 repo의 hook, permission, `env`, `.mcp.json`을 쓰지 않음 | 1차 |
| self-hosted environment의 runner image | 그 environment의 cloud session과 thread | runner host의 `~/.claude/` | runner CLI | Team과 Enterprise만. Owner가 켬 | 1차 |
| server-managed settings의 `claudeMd` | cloud session. 그 hook은 Project thread에서도 돔 | claude.ai 관리 화면 | 찾지 못함 | Team과 Enterprise의 Owner만 | 1차 |
| 로컬 thread로 돌리기 | 그 thread | 기기의 `~/.claude/`(이 repo의 `install.sh`) | 기기 CLI | 컴퓨터가 깨어 있고 Remote Control이 켜져 있어야 함 | 1차 |
| cloud session에 내 컴퓨터 folder 연결 | Project 밖에서 직접 시작한 cloud session. 그 컴퓨터에서 도는 명령 | Claude Desktop의 Remote Control 설정 | 해당 없음 | Claude Desktop이 켜져 있어야 함. `~/.claude/CLAUDE.md`를 지시로 읽는지는 문서에 없음 | 1차, 지시는 문서에 없음 |

### 4.2 setup script로 `~/.claude/`를 쓰는 길

cloud environment 문서는 이 길을 직접 권한다([cloud environment 문서][cc-cloud-env], 1차).

> In an Anthropic-hosted environment, add a setup script that writes `~/.claude/CLAUDE.md` for preferences you'd rather not put in a shared repository. Claude Code loads that file as user instructions in the session.

예시는 `mkdir -p ~/.claude`와 heredoc으로 파일을 쓰는 세 줄이고, "Put the script on one of your own environments rather than a shared one."이라고 덧붙인다.

문서가 이 길로 읽힌다고 적은 파일은 `~/.claude/CLAUDE.md` 하나다. settings 문서와 hook 문서는 `~/.claude/settings.json`을 cloud에서 읽지 않는다고 적지만, 표현은 "your copies aren't read"와 "don't read your local `~/.claude/settings.json`"이다([settings 문서][cc-settings], [hooks 문서][cc-hooks], 1차). 둘 다 기기에 있는 파일을 가리킬 뿐, VM 안에서 setup script가 쓴 파일을 읽는지는 말하지 않는다.

VM 안의 `~/.claude/`를 Claude Code가 읽는다고 짐작하게 하는 문장은 셋 있다.

- skills 문서: "Claude Code uses `~/.claude/skills/synced/` for skills downloaded from claude.ai"([skills 문서][cc-skills], 1차). cloud session도 account skill을 읽으므로, VM의 `~/.claude/skills/` 아래를 읽는다.
- self-hosted 문서: "The `settings.json`, `CLAUDE.md`, hooks, agents, commands, and skills in your runner image apply to sessions as the user-level baseline."([self-hosted 설정 문서][cc-sh-config], 1차). 같은 Claude Code가 runner에서는 `~/.claude/` 전체를 사용자 설정으로 읽는다.
- memory 문서: 사용자 `CLAUDE.md`의 import는 "Claude Code loads their imports without the dialog"([memory 문서][cc-memory], 1차).

그러므로 setup script가 쓴 `~/.claude/rules/`, `skills/`, `agents/`도 읽힐 가능성이 크다(추론). Anthropic-hosted environment에서 이것을 보장하는 문장은 없다. `settings.json`의 hook은 더 불확실하다. Anthropic-hosted environment에서 hook이 어디서 오는지 문서가 나열한 것은 "Claude Code runs hooks from your organization's server-managed settings and, outside a project thread, from the repository."뿐이다([cloud environment 문서][cc-cloud-env], 1차). 문서에 있는 길만 쓰려면 rules 내용을 `~/.claude/CLAUDE.md` 하나에 이어 붙이거나, `CLAUDE.md`에서 `@path`로 import하는 편이 안전하다(추론).

### 4.3 project instructions

길이 제한은 16,000자이고, coordinator와 새 thread 모두에 간다. 로컬 thread도 받는다. "You change project settings at claude.ai/code or in the desktop app, not in `settings.json`."이고 "Changes to instructions, repositories, and environment in **Project settings** reach new threads, not threads already running."이다([Projects 문서][cc-projects], 1차).

이 repo의 사용자 지시 파일 크기를 2026-12-18에 `wc -m`으로 재 보았다. `user/shared/CLAUDE.md`가 4,835자, `user/shared/rules/*.md` 셋이 합쳐 6,159자, 모두 10,994자다. 16,000자 안에 들어가지만, Project마다 붙여 넣어야 하고 Project 고유의 지시와 한도를 나눠 써야 한다(추론).

### 4.4 account skill과 account plugin

- account skill은 claude.ai/customize/skills에서 관리한다. "Claude Code downloads synced skills and never uploads them."이므로 Claude Code 쪽에서 올리는 길은 없다([skills 문서][cc-skills], 1차). 이 repo는 이미 `claude-ai/skills/`를 손으로 올리는 방식으로 이 길을 쓴다.
- account plugin은 claude.ai/customize/plugins에서 "**Add > Add marketplace**"로 GitHub repo를 붙이거나 zip을 올린다. 갱신은 "plugins from a marketplace or the directory update from their source. After a new version syncs from the source, you get it on your account automatically, with nothing to accept."다([plugin 문서][cd-plugins], 1차).
- plugin 설치 문서의 **Cloud session** tab은 이렇게 적는다. "To use a plugin in a cloud session, add it to your claude.ai account at claude.ai/customize/plugins, then start a new session." 이어서 "Plugins you install on your computer at user or local scope aren't available in cloud sessions."([plugin 설치 문서][cc-plugins-install], 1차)
- plugin은 항상 읽히는 지시를 담지 못한다. "To include instructions in a plugin, write them as a skill. Claude Code doesn't load a `CLAUDE.md` at the plugin root"([plugin 구성 요소 문서][cc-plugins-components], 1차). plugin의 SessionStart hook은 stdout을 context에 넣을 수 있지만([hooks 문서][cc-hooks], 1차), account plugin의 hook이 cloud thread에서 도는지는 문서에 없다.

### 4.5 connector

cloud session은 claude.ai connector를 받고 "The cloud host passes them in"이다([MCP 문서][cc-mcp], 1차). cloud thread는 environment의 network가 허용하는 connector만 받는다. personal environment에서는 "the MCP connectors you enable work without adding their hosts to the **Allowed domains** field, because connector traffic travels through Anthropic's servers."다([cloud environment 문서][cc-cloud-env], 1차). 이 repo의 `user/shared/mcp/`에 선언한 stdio server(예: `claude mcp add`로 넣는 것)는 이 길로 가지 않는다(E10).

### 4.6 repo에 commit

독립 cloud session은 repo가 하나일 때 repo의 `.claude/settings.json` hook, `deny`와 `ask` rule, `.mcp.json`까지 읽는다. cloud thread는 `CLAUDE.md`, rules, skill, agent, command만 읽는다(1.3절). 이 길은 그 repo 안에서만 통하고, 모든 Project와 repo에 공통인 사용자 설정을 옮기는 길은 아니다(추론).

### 4.7 self-hosted environment와 server-managed settings

- self-hosted environment는 "public beta for Team and Enterprise organizations"다([self-hosted 문서][cc-sh], 1차). runner가 host의 `~/.claude/`를 snapshot해 session마다 사용자 설정으로 넣는다(4.2절). Projects 문서는 self-hosted thread가 repo skill을 건너뛸 수 있다고 적는다.
- server-managed settings는 "available for Claude for Teams and Claude for Enterprise customers"이고 Owner가 고친다([server-managed 문서][cc-sms], 1차). `claudeMd` key는 "Inject CLAUDE.md-style instructions as organization-managed memory without deploying a separate file."이다([settings reference][cc-settings-ref], 1차). cloud session은 이것을 받는다. "Fetched from Anthropic's servers when the session starts."([cloud environment 문서][cc-cloud-env], 1차)

두 길 모두 개인 plan에는 없다. 사용자의 plan이 Team이나 Enterprise가 아니면 고를 수 없다.

### 4.8 cloud session에 내 컴퓨터 folder 연결

cloud 문서는 cloud session이 사용자의 컴퓨터를 쓰는 길을 적는다([cloud 문서][cc-web], 1차).

> Connect your computer to a cloud session so Claude can use tools and files that are only on that computer.

조건은 "You can connect a computer on Pro, Max, Ultra, and Team plans, in sessions you start yourself outside a project."이고, Claude Desktop이 켜져 있어야 한다. 연결하면 "commands start in the folder, but Claude can reach files outside it."이며, 제한하는 방법은 "add deny rules to `~/.claude/settings.json` on your computer."다.

이 문서는 연결한 컴퓨터의 `~/.claude/settings.json` deny rule이 그 컴퓨터에서 도는 명령에 적용된다고 적는다. 그러나 cloud session이 그 컴퓨터의 `~/.claude/CLAUDE.md`, rules, skill을 지시로 읽는다는 문장은 없다. 또 Project 밖의 session에서만 되므로 Project thread에는 쓸 수 없다. Project에서 내 컴퓨터를 쓰는 길은 로컬 thread다(1.5절).

## 5. setup script의 동작

### 5.1 어디서 고치는가

- 고치는 곳: "Add, edit, and archive environments from the environment selector under the message box on the screen where you start a new session at claude.ai/code." desktop app에서도 된다([cloud environment 문서][cc-cloud-env], 1차).
- 크기: "Enter the script in the box that opens, or select **Choose file** to replace the box's contents with the text of a file up to 64 KB." 입력란에 직접 쓸 때의 한도는 적혀 있지 않다.
- CLI: "`/remote-env` only sets the default: it doesn't start a session, and it can't add or edit environments."
- Claude에게 맡기기: "To change a personal environment, ask Claude in a cloud session that uses the environment." Claude가 제안을 card로 보여 주고 사용자가 받아들이면 저장된다.
- 누가 보는가: "Anyone who uses the environment can read its environment variables and setup script."

### 5.2 personal, shared, Default

- "Environments you create are personal to your account; shared environments created by an Owner appear in the selector alongside them." shared environment는 Team과 Enterprise의 Owner가 만든다.
- **Default**는 onboarding이 만들며 "**Default** defines no environment variables or setup script"다. 문서는 **Default**를 찾는 방법을 "Add or edit an environment" 절차 안에서 설명한다. shared environment로 바꿀 수 있는 것은 "one of your own environments other than **Default**"다.

### 5.3 Project가 environment를 고르는 방법

- Projects 문서: "Cloud threads use a default environment until you pick one in **Project settings > Environment**."([Projects 문서][cc-projects], 1차)
- cloud environment 문서: "Threads in a project use the environment set in the project's settings instead."이고, 조직이 personal environment를 끄는 절에서 "projects with no environment selected can still run in built-in environments that Anthropic manages, instead of your shared ones."라고 적는다([cloud environment 문서][cc-cloud-env], 1차).

앞 문장의 "a default environment"가 사용자의 **Default**를 가리키는지는 분명하지 않다. 뒤 문장은 environment를 고르지 않은 Project가 Anthropic이 관리하는 기본 환경에서 돌 수 있다고 읽힌다. 그러므로 사용자의 environment에 둔 setup script를 Project thread에서 쓰려면 Project마다 **Project settings > Environment**에서 그 environment를 직접 골라야 한다(추론).

### 5.4 실행 시점과 cache

- 시점: "A setup script is a Bash script that runs when a new cloud session starts, before Claude Code launches." 빠른 시작 문서는 순서를 "your repository is cloned to an Anthropic-managed VM, and your setup script runs if configured."라고 적는다([빠른 시작 문서][cc-web-qs], 1차). 그래서 setup script는 clone된 repo를 읽을 수 있다.
- 권한: "Scripts run as root on Ubuntu 24.04". home은 `/root`다. 확인 방법의 경로가 `/root/.claude/CLAUDE.md`다.
- 환경 변수: "the script runs before the session sets the environment's environment variables."
- cache: "The setup script runs the first time you start a session in an environment. When setup completes within roughly five minutes, Anthropic snapshots the filesystem and reuses that snapshot as the starting point for later sessions."
- 다시 도는 때: "You change the environment's setup script or allowed network hosts", "The cache expires, after roughly two days"
- 돌지 않는 때: "the setup script doesn't run when a session's VM is restored after being idle."
- 예외: script에 `with-network-secrets`가 있으면 "the script can run again in each new session."
- 실패: "if the script exits non-zero, the session fails to start or starts without whatever the script failed to install."

이 cache 규칙 때문에, setup script가 repo의 최신 파일을 받아 오게 하면 repo를 고친 뒤 최대 약 이틀 동안 새 session이 옛 파일로 시작할 수 있다(추론). script 안에 받을 commit hash를 적어 두면, 설정을 바꿀 때마다 script가 바뀌어 cache가 다시 만들어진다(추론, "You change the environment's setup script"에 근거).

### 5.5 network 수준과 GitHub

수준은 셋이다.

| 수준 | 나가는 연결 |
|---|---|
| **None** | "No outbound network access through the session's network" |
| **Limited** | "The default allowlist of package registries, GitHub, and cloud SDKs while **Allow package managers** is checked, plus any domains you list." |
| **Full** | "Any domain" |

새 environment와 **Default**는 **Limited**에 **Allow package managers**가 켜진 상태다. 기본 허용 목록의 "Version control" 묶음에 `github.com`, `api.github.com`, `raw.githubusercontent.com`, `objects.githubusercontent.com`, `codeload.github.com` 등이 있다([cloud environment 문서][cc-cloud-env], 1차).

GitHub 요청은 따로 GitHub proxy를 지난다. "In Anthropic-hosted environments, all GitHub operations go through a dedicated proxy that keeps your real GitHub credentials outside the session's VM, independent of the environment's access level." proxy의 repo 범위는 이렇다.

> **Repository scope**: the proxy serves GitHub API requests for the repositories attached to the session. An API request for another repository gets a 403 whose message starts with `GitHub access to` and contains `is not enabled for this session`. A source archive you fetch over a `github.com/{owner}/{repo}/archive/` or `codeload.github.com` URL gets that same 403 when the repository isn't attached, even a public one.

이어서 `raw.githubusercontent.com`을 따로 적는다.

> Committed files from public repositories arrive through `raw.githubusercontent.com`, which the security proxy handles instead. That domain is on the default allowlist, so those files stay reachable as long as the environment's network access allows that list.

두 질문에 대한 답은 다음과 같다.

- **`raw.githubusercontent.com`에서 파일 받기**: 된다(1차). **Limited**에서 **Allow package managers**가 켜져 있거나 **Full**이면 된다.
- **session에 붙지 않은 public repo의 `git clone`**: 문서에 없다. 문서가 적은 것은 붙지 않은 repo의 API 요청과 archive 요청이 public repo라도 403을 받는다는 것까지다. 빠른 시작 문서의 "With this connection, a session can clone any public repository"는 GitHub 연결 절에 있어서, session이 작업할 repo로 고를 수 있는 범위를 말하는 것으로 읽힌다([빠른 시작 문서][cc-web-qs], 1차, 읽는 방식은 추론). self-hosted 문서는 Anthropic git proxy가 "Anthropic supplies git credentials for the repositories that are part of the session, not for other repositories on the same git host."라고 적는데, 이것은 self-hosted runner 이야기다([self-hosted 배포 문서][cc-sh-deploy], 1차). 붙지 않은 public repo의 clone이 proxy에서 막힐 가능성이 있으므로, 문서로 보장되는 길은 `raw.githubusercontent.com`에서 파일을 하나씩 받는 방법이다(추론).

설정 repo를 Project의 repo로 더하면 모든 thread가 그것을 clone하므로 setup script가 clone에서 파일을 복사할 수도 있다. 그러나 thread는 더한 repo의 `CLAUDE.md`와 `.claude/skills/`까지 읽으므로, 이 repo의 작업 지시(`CLAUDE.md`)와 project scope skill이 모든 thread에 들어간다(1.3절에서 추론).

### 5.6 비용

cloud 문서는 "It counts toward your plan's usage limits alongside the rest of your Claude and Claude Code usage, and there's no separate charge for the cloud VM."이라고 적는다([cloud 문서][cc-web], 1차). setup script는 Claude Code가 뜨기 전에 도므로 model token을 쓰지 않고, cache가 있으면 약 이틀에 한 번만 돈다(추론). `CLAUDE.md`가 매 session context에 들어가는 비용은 기기의 Claude Code와 같다(추론).

## 6. Claude Duet

### 6.1 정체

support 문서(수정 2026-12-18)의 첫 문장은 "Claude Duet is an app where you message Claude the way you'd message a person, and Claude can start work before you ask."다([Duet 시작 안내][sc-duet], 1차). 2026-10-21에 research preview로 나왔고([Duet 소개 글][cb-duet], 1차), 2026-12-10에 waitlist를 걷었다([Duet waitlist 해제 글][cb-duet-lifted], 1차).

- **plan**: "Claude Duet is available on Pro, Max, Ultra, and Team plans in supported countries, with no waitlist." Enterprise는 private beta다. 청구 국가가 UK, Switzerland, EEA이면 아직 쓸 수 없다.
- **어디서**: iPhone, Android, Mac app과 claude.ai/duet. Mac app은 Apple silicon과 macOS 26.5 이상이 필요하다([Duet Mac 안내][sc-duet-mac], 1차).
- **어디서 도는가**: "It works on its own computer in the cloud, so it can keep working after you close the app." 안전 글은 "an agent that uses a cloud-based computer, or your own if you allow it"이라고 적는다([Duet 안전 글][cb-duet-safety], 1차).

### 6.2 claude.ai와 Claude Code와의 관계

- **계정**: "Claude Duet uses your Claude account settings and your plan usage limits."([Duet 시작 안내][sc-duet], 1차)
- **다른 Claude 제품을 다룸**: "Claude Duet can work with your projects, Claude Code sessions, and Cowork tasks. For example, you can ask it to start a Claude Code session or to post an update in a project." classic project에는 메시지를 보내지 못한다.
- **Claude Code와 나누는 것**: 안전 장치 하나를 Claude Code에서 가져왔다. "A separate, automated check runs alongside important actions, built on the auto mode classifier from Claude Code and extended for Claude Duet."([Duet 안전 글][cb-duet-safety], 1차) Duet이 Claude Code session으로 돈다는 문장은 찾지 못했다.

### 6.3 설정과 계정 동기화

| 설정 | 문서가 적는 것 | 계정과 함께 쓰는가 |
|---|---|---|
| memory | "Claude Duet also uses the memory from your Claude account, so details Claude remembered from your earlier chats are visible."([Duet 안전 글][cb-duet-safety]) | 그렇다 |
| skill, plugin | "Claude Duet uses memory, skills, and plugins from your Claude account"([Duet 제품 페이지][cp-duet]) | 그렇다 |
| connector | "The apps you have connected to Claude carry over to Claude Duet, and switching an app off in one place switches it off in both."([Duet 안전 글][cb-duet-safety]) | 그렇다 |
| 과거 대화 검색 | "This uses the same Search and reference chats setting as Claude."([Duet 시작 안내][sc-duet]) | 그렇다 |
| 규칙과 지시 | "go to Settings > Rules or Rules and instructions"([Duet 시작 안내][sc-duet]) | 문서에 없음. claude.ai의 Instructions for Claude와의 관계를 적지 않는다 |
| MCP server | connector와 marketplace plugin만 언급한다. local MCP server는 언급이 없다 | 문서에 없음 |
| folder | Mac app에서 Settings > This Mac에 더한 folder. 읽기만 한다. "Adding a folder doesn't let Claude change the files in it." | Mac마다 |
| 다른 Claude app 접근 범위 | web은 Settings > General, Mac은 Settings > Connections > Other Claude apps의 "Change Claude's access" | Duet 설정 |

### 6.4 `~/.claude`와 사용자 folder

- web과 mobile: "It can't see the files on your computer, except files you attach, drop in, or open with the Mac app."
- Mac app의 folder: "Claude can also search and read files in folders you add in Settings > This Mac, even while your Mac is locked. ... You can add your home folder, except its Library and hidden files. You can't add system or source code folders. Files Claude uses are processed on Anthropic's servers"([Duet Mac 안내][sc-duet-mac], 1차, 수정 2026-12-11)
- Team과 Enterprise에서는 "Apps and folders follow your organization's Computer use setting for Claude Desktop, which is off by default."이다.

그러므로 Duet이 `~/.claude/` 아래의 사용자 설정을 지시로 읽는 길은 문서에 없다. folder로 더해도 숨김 디렉터리는 빠지고, 읽는다 해도 파일 검색 대상일 뿐 자동으로 읽는 지시 파일로 다룬다는 문장은 없다(추론). Duet이 사용자 설정을 따르게 하는 문서화된 길은 계정의 skill, plugin, memory와 Duet 자신의 "Rules and instructions"다. Duet이 시작하는 Claude Code session은 그 session이 도는 surface의 규칙대로 설정을 읽는다(3절에서 추론).

## 7. surface마다 문서화된 전달 경로 요약

이 절은 3절과 4절을 surface별로 다시 묶은 것이다. 새로운 근거는 없다.

| surface와 역할 | 사용자 지시(`CLAUDE.md`, rules)가 닿는 문서화된 길 | skill이 닿는 길 | hook과 permission이 닿는 길 |
|---|---|---|---|
| 기기의 Claude Code | `install.sh`의 symlink | `~/.claude/skills/`, account skill | `~/.claude/settings.json` |
| 독립 cloud session | setup script로 쓴 `~/.claude/CLAUDE.md`. repo의 `CLAUDE.md` | account skill, repo의 `.claude/skills/` | repo의 `.claude/settings.json`(repo 하나일 때). server-managed(Team, Enterprise) |
| cloud thread | setup script로 쓴 `~/.claude/CLAUDE.md`(추론). project instructions. project memory. repo의 `CLAUDE.md` | account skill, account plugin, repo의 `.claude/skills/` | server-managed hook(Team, Enterprise). repo hook은 돌지 않음 |
| coordinator | project instructions. project memory | 문서에 없음 | 문서에 없음 |
| 로컬 thread | 기기의 `~/.claude/`. project instructions | 기기의 skill과 account skill | 기기의 `settings.json` |
| claude.ai chat | Instructions for Claude. classic project instructions | account skill | 해당 없음 |
| Claude Duet | Duet의 Rules and instructions. 계정 memory | account skill | 해당 없음 |

## 8. 결정에 주는 함의

이 절은 모두 추론이다. 앞 절의 1차 근거를 결정 질문에 맞춰 묶었다.

### 8.1 setup script 후보의 평가

- 문서로 보장되는 부분: personal environment의 setup script가 `raw.githubusercontent.com`에서 이 public repo의 파일을 받아 `~/.claude/CLAUDE.md`를 쓰면, 그 environment에서 도는 독립 cloud session이 그 파일을 사용자 지시로 읽는다(4.2절, 5.5절).
- 문서로 보장되지 않는 부분은 넷이다. 첫째, Project thread가 같은 파일을 읽는지. 둘째, `~/.claude/rules/`, `skills/`, `agents/`, `settings.json`을 같은 방법으로 쓰면 읽히는지. 셋째, 붙지 않은 public repo를 `git clone`할 수 있는지. 넷째, environment를 고르지 않은 Project가 어느 environment를 쓰는지.
- 위험을 줄이는 구성: rules 내용을 `~/.claude/CLAUDE.md` 하나에 이어 붙이거나 `@path` import로 묶는다. 받을 commit hash를 script에 적어 cache 갱신 시점을 직접 정한다. Project마다 그 environment를 직접 고른다. 처음 한 번은 thread에서 `/context`나 그에 해당하는 확인으로 `/root/.claude/CLAUDE.md`가 Memory files에 있는지 본다.
- 이 길은 coordinator에 닿지 않는다. coordinator에 닿는 문서화된 길은 project instructions와 project memory뿐이고, project instructions는 Project마다 따로 붙여 넣어야 한다.
- hook과 permission rule은 개인 plan의 Anthropic-hosted environment에 넣는 문서화된 길이 없다. 꼭 필요한 일은 로컬 thread로 돌린다.

### 8.2 repo의 범위와 이름

- Claude Code 문서도 이 장소들을 "surface"라고 부른다. cloud environment 문서는 cloud session을 시작하는 곳들을 "Each of these surfaces"라고 적고, plugin 설치 문서는 "on any surface you use"라고 적는다.
- 사용자 설정이 실제로 닿는 단위는 surface보다 "설정을 어디서 가져오는가"로 나뉜다. 기기의 `~/.claude/`에서 가져오는 surface(기기의 Claude Code, 로컬 thread)와 claude.ai 계정에서 가져오는 surface(cloud session, cloud thread, chat, Duet)가 있다. coordinator는 문서상 계정 쪽에서도 project instructions와 memory만 받는다.
- setup script와 project instructions는 claude.ai 웹 화면에 사람이 붙여 넣는 설정이다. 이 repo가 이미 `claude-ai/instructions.md`를 다루는 방식과 같은 종류다. repo의 범위 규칙으로 어떤 관리 수준에 둘지는 사용자가 정할 일이다.
- Duet과 claude.ai chat은 Claude Code가 아니다(2절). repo가 이들을 다루면 "Claude Code 설정"이라는 지금 이름보다 범위가 넓어진다. thread는 Claude Code이므로 thread만 다룬다면 이름과 범위가 어긋나지 않는다. coordinator는 문서상 미정이다.

## 9. 이전 조사와 비교

[이전 조사][prev](2026-12-16)의 다음 내용은 오늘 다시 연 문서에서도 그대로다.

- cloud thread는 repo root의 `CLAUDE.md`, `.claude/CLAUDE.md`, `.claude/rules/`를 시작 때 읽고, repo의 `.claude/settings.json` permission rule을 읽지 않는다(이전 4.4절, 2.2절).
- project instructions는 16,000자까지다(이전 5.2절).
- 로컬 thread는 project instructions를 받지만 memory 파일은 읽지 않고, Claude Code v2.1.302 이상이 필요하다(이전 6.3절).
- cloud session에는 사용자의 `~/.claude/CLAUDE.md`가 오지 않는다(이전 3.1절).
- GitHub proxy는 session에 붙은 repo의 API 요청만 처리하고, branch 삭제와 tag push를 막는다(이전 3.1절, 2.2절).
- support 문서의 "Every thread starts with the project's instructions, cloud threads also start with its files, repositories, and memory"는 수정일 2026-12-09로 같다.

이전 조사가 다루지 않았고 이번에 더한 것은 다음과 같다.

- cloud thread가 repo의 skill, agent, command를 읽는 조건과 예외(2026-10-01 전 thread 등).
- setup script로 `~/.claude/CLAUDE.md`를 쓰는 문서화된 길.
- GitHub proxy가 붙지 않은 public repo의 archive와 `codeload.github.com` 요청에 403을 준다는 문장과 `raw.githubusercontent.com` 문장. 이 두 문장이 이전 조사 때도 문서에 있었는지는 확인하지 못했다.
- Project의 coordinator가 무엇을 받는지와, 받는다고 문서에 없는 것.
- Claude Duet.

이름도 달라졌다. 이전 조사는 새 방식을 "새 project(beta)"라고 불렀다. 오늘의 Claude Code 문서는 이것을 "Projects"라고 부르고 "public beta on Pro, Max, Ultra, Team, and Enterprise plans"라고 적으며, 예전 방식을 "classic projects"라고 부른다. 이 문서는 문서를 따라 Project와 classic project로 쓴다.

## 확인하지 못한 것

2026-12-23에 이 가운데 thread가 읽는 파일과 연결하지 않은 public repo의 clone을 실험했다. 결과는 ADR 0196에 있다. 아래는 조사일의 기록 그대로다.

- coordinator가 Claude Code session인지, 어디서 도는지, environment와 setup script를 쓰는지, repo의 `CLAUDE.md`, connector, account skill, account plugin, Instructions for Claude를 읽는지. 어느 문서에도 없다.
- claude.ai의 Instructions for Claude가 cloud session, cloud thread, coordinator, Duet에 들어가는지.
- setup script로 쓴 `~/.claude/CLAUDE.md`를 Project의 cloud thread가 읽는지. 독립 cloud session에 대해서만 문서가 있다.
- setup script로 쓴 `~/.claude/rules/`, `skills/`, `agents/`, `commands/`, `settings.json`을 Anthropic-hosted cloud session이 읽는지.
- session에 붙지 않은 public repo를 setup script에서 `git clone`할 수 있는지.
- environment를 고르지 않은 Project의 thread가 사용자의 **Default** environment를 쓰는지, Anthropic이 관리하는 기본 환경을 쓰는지.
- setup script 입력란에 직접 쓸 때의 크기 한도. 파일로 올릴 때의 64 KB만 적혀 있다.
- account plugin의 hook이 cloud thread에서 도는지.
- 내 컴퓨터 folder를 연결한 cloud session이 그 컴퓨터의 `~/.claude/CLAUDE.md`, rules, skill을 지시로 읽는지.
- Project thread를 위한 cloud environment를 고치거나 project instructions를 쓰는 CLI나 API.
- Claude Duet의 "Rules and instructions"가 claude.ai의 Instructions for Claude와 같은 설정인지.
- Claude Duet이 Claude Code를 엔진으로 쓰는지.
- 위 항목은 직접 실험하지 않았다. 이 조사는 문서만 읽었다. 실험으로 확인할 수 있는 것(thread에서 `/root/.claude/` 아래 파일이 읽히는지, 붙지 않은 public repo의 clone)은 cloud session 한두 개로 확인할 수 있다.

## 참고 자료

모든 페이지는 2026-12-18에 열었다. support.claude.com 문서 뒤의 날짜는 페이지 안 `dateModified` 값이고, claude.com 글 뒤의 날짜는 `datePublished` 값이다.

### Claude Code 문서

- [cc-projects] Claude Code 문서, "Let Claude coordinate ongoing work with Projects".
- [cc-cloud-env] Claude Code 문서, "Configure cloud environments".
- [cc-web] Claude Code 문서, "Use Claude Code in the cloud".
- [cc-web-qs] Claude Code 문서, "Get started with Claude Code in the cloud".
- [cc-settings] Claude Code 문서, "Settings files and precedence", "Settings in cloud sessions" 절.
- [cc-settings-ref] Claude Code 문서, "All settings", `claudeMd` 절.
- [cc-memory] Claude Code 문서, "How Claude remembers your project".
- [cc-claude-dir] Claude Code 문서, "Explore the .claude directory".
- [cc-skills] Claude Code 문서, "Extend Claude with skills".
- [cc-plugins-install] Claude Code 문서, "Install and manage plugins".
- [cc-plugins-loading] Claude Code 문서, "Plugin loading reference".
- [cc-plugins-components] Claude Code 문서, "Add components to a plugin".
- [cc-mcp] Claude Code 문서, "Connect Claude Code to tools via MCP", "How connectors reach Claude Code" 절.
- [cc-hooks] Claude Code 문서, "Hooks reference".
- [cc-sms] Claude Code 문서, "Configure server-managed settings".
- [cc-sh] Claude Code 문서, "Self-hosted environments".
- [cc-sh-config] Claude Code 문서, "Customize sessions in self-hosted environments".
- [cc-sh-deploy] Claude Code 문서, "Deploy self-hosted environments to production", "Use the Anthropic git proxy" 절.
- [cc-rc] Claude Code 문서, "Continue local sessions from any device with Remote Control".
- [cc-desktop] Claude Code 문서, "Desktop application".
- [cc-platforms] Claude Code 문서, "Platforms and integrations".

### claude.ai, Cowork, plugin

- [sc-projects] Claude Help Center, "What are projects?". 수정 2026-12-09.
- [sc-unified] Claude Help Center, "Claude Cowork and chat are one Claude". 수정 2026-12-15.
- [sc-personal] Claude Help Center, "Use Claude's personalization features". 수정 2026-12-12.
- [cd-cowork] Claude 문서, "Claude Cowork and chat in one conversation".
- [cd-plugins] Claude 문서, "Plugins".
- [cd-plugins-platform] Claude 문서, "Plugin feature support across platforms".
- [cb-projects] Claude 글, "Projects redesigned: from folder to conversation". 게시 2026-09-17.

### Claude Duet

- [sc-duet] Claude Help Center, "Get started with Claude Duet". 수정 2026-12-18.
- [sc-duet-mac] Claude Help Center, "Install and use Claude Duet for Mac". 수정 2026-12-11.
- [cb-duet] Claude 글, "Introducing Claude Duet". 게시 2026-10-21.
- [cb-duet-lifted] Claude 글, "Work has a new rhythm with Claude Duet". 게시 2026-12-10.
- [cb-duet-safety] Claude 글, "Claude Duet Safety, Privacy, and Security". 게시 2026-10-23.
- [cp-duet] Claude 제품 페이지, "Claude Duet".

### 이 repo

- [prev] `docs/research/anthropic-repo-access.md`, 2026-12-16 조사.

[cc-projects]: https://code.claude.com/docs/en/claude-projects
[cc-cloud-env]: https://code.claude.com/docs/en/cloud-environments
[cc-web]: https://code.claude.com/docs/en/claude-code-on-the-web
[cc-web-qs]: https://code.claude.com/docs/en/web-quickstart
[cc-settings]: https://code.claude.com/docs/en/settings#settings-in-cloud-sessions
[cc-settings-ref]: https://code.claude.com/docs/en/settings-reference#claudemd
[cc-memory]: https://code.claude.com/docs/en/memory
[cc-claude-dir]: https://code.claude.com/docs/en/claude-directory
[cc-skills]: https://code.claude.com/docs/en/skills
[cc-plugins-install]: https://code.claude.com/docs/en/plugins/install
[cc-plugins-loading]: https://code.claude.com/docs/en/plugins/loading
[cc-plugins-components]: https://code.claude.com/docs/en/plugins/components
[cc-mcp]: https://code.claude.com/docs/en/mcp#how-connectors-reach-claude-code
[cc-hooks]: https://code.claude.com/docs/en/hooks
[cc-sms]: https://code.claude.com/docs/en/server-managed-settings
[cc-sh]: https://code.claude.com/docs/en/self-hosted-environments
[cc-sh-config]: https://code.claude.com/docs/en/self-hosted-environments-configuration
[cc-sh-deploy]: https://code.claude.com/docs/en/self-hosted-environments-deploy
[cc-rc]: https://code.claude.com/docs/en/remote-control
[cc-desktop]: https://code.claude.com/docs/en/desktop
[cc-platforms]: https://code.claude.com/docs/en/platforms
[sc-projects]: https://support.claude.com/en/articles/9517075-what-are-projects
[sc-unified]: https://support.claude.com/en/articles/16761823-claude-cowork-and-chat-are-one-claude
[sc-personal]: https://support.claude.com/en/articles/10185728-use-claude-s-personalization-features
[cd-cowork]: https://claude.com/docs/cowork/overview
[cd-plugins]: https://claude.com/docs/plugins/overview
[cd-plugins-platform]: https://claude.com/docs/plugins/platform-support
[cb-projects]: https://claude.com/resources/articles/projects-redesigned
[sc-duet]: https://support.claude.com/en/articles/17631495-get-started-with-claude-duet
[sc-duet-mac]: https://support.claude.com/en/articles/18942477-install-and-use-claude-duet-for-mac
[cb-duet]: https://claude.com/resources/articles/claude-duet
[cb-duet-lifted]: https://claude.com/resources/articles/claude-duet-waitlist-lifted
[cb-duet-safety]: https://claude.com/resources/articles/claude-duet-safety-privacy-and-security
[cp-duet]: https://claude.com/product/claude-duet
[prev]: anthropic-repo-access.md
