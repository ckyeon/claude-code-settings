# Anthropic 제품의 repo 접근과 자동으로 읽는 파일 조사

조사일은 2026-12-16이다. 아래 사실은 모두 이날 직접 연 공식 문서에서 가져왔다. support.claude.com 문서는 페이지에 적힌 마지막 수정 시각을 참고 자료에 함께 적었다. code.claude.com과 claude.com/docs 문서는 페이지에 수정 날짜가 없어 연 날짜만 적었다. 열지 못했거나 문서가 말하지 않는 것은 "확인하지 못한 것"에 모았다.

조사 질문은 여러 agent가 project마다 repo에 두는 짧은 Markdown 상태 파일 하나를 함께 읽으려 할 때 Anthropic 제품이 그 파일에 어떻게 닿는지다. 기다리는 결정은 세 가지다.

- claude.ai chat이 그 파일을 읽기만 할지, 고치고 push까지 할지
- 어떤 파일 이름을 쓸지. 일부 agent는 특정 이름을 자동으로 읽는다
- 파일에 "지난 일은 git history에 있다"고 써도 되는지. 모든 agent가 git history를 볼 수 있을 때만 맞는 말이다

근거 수준은 다음 네 가지로 적는다.

- **1차**: 주장한 당사자의 공식 문서를 직접 열어 확인했다.
- **2차**: 다른 사람이 옮긴 글로만 확인했다. 이 문서에는 2차 근거를 쓰지 않았다.
- **일화**: 측정 없이 개인이 보고한 경험이다. 이 문서에는 없다.
- **추론**: 이 문서를 쓰면서 자료를 근거로 내린 판단이다. 자료가 직접 말하지는 않는다.

용어는 다음처럼 쓴다.

- **claude.ai chat**: claude.ai의 대화 화면이다. web, Claude desktop app, Claude mobile app(iOS, Android)에서 같은 계정으로 쓴다.
- **unified Claude**: chat과 Cowork를 한 대화로 합친 새 화면이다. Pro, Max, Ultra plan에 단계적으로 배포 중이다([unified 안내][sc-unified], 1차).
- **cloud session**: Claude Code가 cloud VM에서 도는 session이다. claude.ai/code, 즉 Claude Code on the web에서 시작하는 session이 이것이다([cloud 문서][cc-web], 1차).
- **classic project**: claude.ai chat의 예전 project다. 대화 묶음과 project knowledge, project instructions로 이루어진다.
- **새 project(beta)**: project 하나가 대화 하나이고, Claude가 일을 thread로 나눠 cloud session으로 돌리는 새 방식이다([What are projects][sc-projects], [Projects 문서][cc-projects], 1차).
- **auto memory**: Claude Code가 스스로 쓰는 메모 디렉터리다. 색인 파일 이름은 `MEMORY.md`다.

## 질문별 결론

1. **claude.ai chat이 GitHub repo를 읽는 길**: 문서화된 길은 다섯이다. 내장 GitHub integration(chat과 classic project knowledge), GitHub의 remote MCP server를 custom connector로 붙이는 방법, 파일 직접 upload, 새 project(beta)의 cloud thread, 그리고 code execution sandbox의 network 접근이다. 내장 integration은 private repo를 지원하지만 commit history를 가져오지 않고, project에서는 사용자가 "Sync now"를 눌러야 갱신된다. unified Claude에서는 "Add from GitHub"를 지원하지 않는다. commit history를 볼 수 있다고 문서가 직접 말하는 길은 GitHub MCP connector(`list_commits`, `get_commit`)뿐이다. 새 project의 cloud thread와 sandbox의 `git clone`도 git으로 history를 볼 수 있다고 추론하지만, 문서가 그렇게 적지는 않는다.
2. **claude.ai chat이 repo에 쓰는 길**: 내장 GitHub integration은 읽기 전용이다. 쓰기는 GitHub MCP connector의 쓰기 tool(`create_or_update_file`, `push_files`, `create_pull_request`)이나 새 project(beta)의 cloud thread로 한다. connector는 tool마다 Always allow, Needs approval, Blocked를 고를 수 있지만, unified Claude의 Auto mode에서는 Needs approval tool도 검사가 막지 않으면 묻지 않고 실행된다. 쓸 수 있는 branch는 GitHub 쪽 권한과 branch protection이 정한다. Anthropic의 GitHub proxy는 branch 삭제와 tag push만 막고 어느 branch에 push하는지는 제한하지 않는다.
3. **Claude Code on the web과 chat의 차이**: cloud session은 repo를 cloud VM에 clone해서 Claude Code로 작업하고 새 branch를 GitHub에 push하며 PR을 만든다. GitHub 연결이 필요하고, private repo는 Claude GitHub App 설치나 `/web-setup`으로 넘긴 `gh` token이 있어야 한다. remote가 없는 repo는 terminal에서 `claude --cloud`로 bundle을 올려 cloud session을 시작할 수 있지만, 그 session은 GitHub가 아닌 곳으로 결과를 push하지 못한다. chat은 repo를 clone하지 않고 파일 내용을 대화에 넣는다.
4. **Claude Code가 자동으로 읽는 파일**: session 시작 때 `CLAUDE.md`, `.claude/CLAUDE.md`, `CLAUDE.local.md`를 작업 디렉터리와 그 위 디렉터리에서 모두 읽고, `paths`가 없는 `.claude/rules/*.md`와 auto memory의 `MEMORY.md` 앞 200줄 또는 25KB를 읽는다. `AGENTS.md`는 v2.1.277부터 기본 설정에서 `CLAUDE.md`류 파일이 하나도 없을 때만 읽는다. 하위 디렉터리의 `CLAUDE.md`는 그 안의 파일을 다룰 때 읽는다. `@path` import는 네 단계까지 펼친다. git status snapshot(현재 branch, `git status`, 최근 commit)도 대화 시작 때 들어간다. auto memory는 기기 안에만 있고 cloud session과 공유되지 않는다.
5. **claude.ai Projects**: classic project의 instructions 길이 제한은 공개 문서에서 찾지 못했다. knowledge는 context window 안에 들어가야 하고, 유료 plan에서는 RAG가 켜져 최대 10배까지 늘어난다. project 파일은 하나에 30MB까지다. GitHub에서 knowledge를 가져올 수 있지만 공유하지 않은 private project에서만 된다. 새 project(beta)의 instructions는 16,000자까지이고, repo는 cloud thread마다 clone되며, thread는 repo의 `CLAUDE.md`와 project memory의 `MEMORY.md`를 시작할 때 읽는다.
6. **remote 없는 로컬 repo**: unified Claude에서는 Claude desktop app에 연결한 folder의 파일을 web과 mobile 대화에서도 읽고 쓸 수 있다. 단, desktop app이 켜져 있어야 하고, Claude는 필요한 파일 하나씩 사본을 cloud로 가져온다. 이 길로 `git log`를 돌릴 수 있다는 문서는 없다. `claude_desktop_config.json`의 로컬 MCP server는 claude.ai와 cloud에서 도는 Cowork session에서 쓸 수 없다고 문서가 적는다. 로컬 repo의 git history까지 보는 문서화된 길은 Claude Code를 거치는 것뿐이다. Remote Control로 Mac의 Claude Code session을 claude.ai/code나 mobile app에서 몰거나, 새 project(beta)의 thread를 Mac에서 돌리는 방법이다.

## 1. claude.ai chat이 GitHub repo를 읽는 방법

### 1.1 한눈에 보기

| 방법 | private repo | 저절로 갱신되는가 | commit history | mobile app | 크기 제한 | 수준 |
|---|---|---|---|---|---|---|
| 내장 GitHub integration, chat에 repo 추가 | 지원. Claude GitHub App 접근 권한 필요 | 문서 없음 | 가져오지 않음 | 문서 없음 | context window | 1차 |
| 내장 GitHub integration, classic project knowledge | 지원. 공유하지 않은 private project에서만 | 아니다. "Sync now"를 눌러야 한다 | 가져오지 않음 | 문서 없음 | context window | 1차 |
| GitHub remote MCP server를 custom connector로 | 지원. GitHub OAuth 권한대로 | 매 tool 호출이 GitHub API를 부른다 | `list_commits`, `get_commit`으로 볼 수 있음 | 연결 뒤 사용 가능 | GitHub API 응답 크기 | 1차, 동작 세부는 GitHub 문서 |
| 파일 upload(chat, project) | 해당 없음 | 아니다. upload한 시점의 사본이다 | 볼 수 없음 | iOS, Android에서 upload 가능 | chat 파일당 500MB, 대화당 20개, project 파일당 30MB | 1차 |
| 새 project(beta)의 cloud thread | 지원. Claude GitHub App 설치와 push 권한 필요 | thread가 시작할 때 새로 clone | git으로 볼 수 있다고 추론 | 지원 | cloud VM 자원 | 1차, history는 추론 |
| code execution sandbox에서 `git clone` | 자격 증명이 없어 안 된다고 추론 | 실행할 때마다 받음 | public repo는 볼 수 있다고 추론 | sandbox는 mobile에서도 켜짐 | 30MB 파일 제한 등 | 추론 |

### 1.2 내장 GitHub integration

claude.com 문서는 이 기능이 모든 plan에 있다고 적는다([GitHub integration][cd-github], 1차).

> It's available on every plan, including Free, and works with public repositories and with private repositories you grant access to.

같은 문서는 무엇을 읽는지 이렇게 적는다.

> Claude reads file names and contents only: it doesn't see commit history, pull requests, or issues.

support 문서도 같은 말을 한다([GitHub support 문서][sc-github], 1차). "Only files (names and contents) in a repo on a specific branch are synced. We do not retrieve commit history, PRs, or other metadata."

- **chat에 추가할 때**: "+" 메뉴의 **Add from GitHub**는 GitHub 계정을 연결한 뒤에만 보인다. repo를 고르면 "Claude adds the repository's URL to your message."라고 문서가 적는다. Claude가 그 URL로 무엇을 언제 읽는지는 문서가 말하지 않는다.
- **classic project에 추가할 때**: project knowledge의 "+"에서 GitHub를 고르고 파일과 folder를 골라 넣는다. 문서 원문은 "You can add repository content only to a private project, one you haven't shared with other people."이다.
- **갱신**: project에서는 "You can click "Sync now" to fetch the latest changes from your repository. This will update all previously selected files and folders."라고 적혀 있다. 자동 sync는 어느 문서에도 나오지 않는다. 그러므로 project에 넣은 파일은 사용자가 Sync를 누를 때까지 옛 내용이다(추론).
- **크기**: "The repositories must fit within Claude's context window."
- **private repo**: Claude GitHub App이 그 repo에 접근할 수 있어야 한다. SSO를 쓰는 GitHub organization은 사용자마다 Claude app을 따로 승인해야 한다.
- **unified Claude**: 제한 목록에 "Add from GitHub isn't supported."가 있다([unified 안내][sc-unified], [unified 문서][cd-cowork], 1차). unified Claude로 옮겨진 계정에서는 이 길이 사라진다.
- **mobile**: 두 문서 모두 mobile app에서 이 기능을 쓸 수 있는지 말하지 않는다.

### 1.3 GitHub remote MCP server를 custom connector로

custom connector는 remote MCP server의 URL을 claude.ai 계정에 붙이는 기능이고, Free plan을 포함한 모든 plan에서 쓸 수 있다(Free는 하나까지)([connector 안내][sc-connectors], 1차). claude.com 문서에는 GitHub의 server를 붙이는 절이 따로 있다([custom connector 문서][cd-custom], 1차).

> Base URL `https://api.githubcopilot.com/mcp/`: you don't register an OAuth client. People sign in to GitHub through a client that Anthropic has already registered with GitHub

같은 절은 읽기 전용으로 쓰려면 `X-MCP-Readonly: true` header를 더하라고 하고, 이미 붙인 connector의 쓰기 tool은 사람마다 **Tool permissions**에서 **Blocked**로 바꿀 수 있다고 적는다.

server는 GitHub가 운영한다. GitHub의 [github-mcp-server README][gh-mcp](commit `c3201da`, 1차)에는 repo tool로 `get_file_contents`, `list_commits`, `get_commit`, `create_or_update_file`, `push_files`, `create_branch`, `create_pull_request` 등이 있다. `get_commit`은 `detail`을 `full_patch`로 주면 파일별 diff를 돌려준다. 이 connector를 쓰면 chat이 commit history와 diff를 읽을 수 있다(1차, GitHub 문서).

connector는 web, desktop app, mobile app에서 쓸 수 있다. support 문서는 "Once you connect to a service on Claude or Claude Desktop, it will be available to use the next time you log in to your account on Claude for iOS or Android."라고 적고, mobile에서 connector를 새로 설치하는 일은 beta라고 한다([connector 안내][sc-connectors], 1차). 연결은 Anthropic의 cloud에서 server로 나가므로 server가 public internet에 열려 있어야 한다([remote MCP 안내][sc-remote-mcp], 1차). GitHub의 hosted server는 이 조건을 만족한다(추론).

### 1.4 파일 upload

chat에는 파일당 500MB, 대화당 20개까지 올릴 수 있고, project 파일은 하나에 30MB까지이며 개수 제한은 없지만 "total content must fit within Claude's context window"다([upload 문서][sc-upload], 1차). iOS와 Android에서도 "+"로 파일을 올릴 수 있다. 문서의 지원 형식 목록에 Markdown은 따로 없고 TXT, HTML, JSON 등이 있다. upload는 그 시점의 사본이므로 history는 없다.

### 1.5 새 project(beta)의 cloud thread

support 문서는 새 project를 이렇게 설명한다([What are projects][sc-projects], 1차).

> In the new version, a project is one conversation: you say what you need as it comes to you, and Claude breaks the work into parallel threads that run in the cloud.

같은 문서에 따르면 "Every thread starts with the project's instructions, cloud threads also start with its files, repositories, and memory"이고, 새 project는 "rolling out in beta on Pro, Max, and Ultra plans in chat, Cowork, and Claude Code"다. Claude Code 문서는 cloud thread가 cloud session이라고 하고, repo를 쓰려면 github.com repo여야 하며 "Your connected GitHub account has push access to the repository, and the Claude GitHub App is installed on it."이라고 적는다([Projects 문서][cc-projects], 1차). mobile app에서도 project를 만들고 쓸 수 있다. thread는 repo를 clone하므로 `git log`를 돌릴 수 있다고 추론하지만, clone 깊이는 문서에 없다.

### 1.6 code execution sandbox

chat의 code execution and file creation은 모든 plan의 web, desktop, mobile에서 쓸 수 있다([파일 생성 문서][sc-files], 1차). 문서는 Team plan 기본값인 "package managers only" 설정을 "Claude can access approved package managers (npm, PyPI, GitHub, etc.)"라고 설명한다. Cowork 문서는 "Standard download sites only" 설정에서 `github.com`이 download 전용이라 `git clone`, `git fetch`, `git pull`은 되고 `git push`는 막힌다고 적는다([Cowork network 문서][cd-cowork-net], 1차). 다만 이 문서는 "When a Cowork task runs on your computer"라는 경우를 다룬다. 이 둘로 보면 chat의 sandbox도 public repo를 clone해서 `git log`를 볼 수 있을 것이다(추론). private repo에 쓸 자격 증명을 sandbox에 넣는 문서화된 방법은 찾지 못했다.

## 2. claude.ai chat이 repo에 쓰는 방법

| 방법 | 무엇을 쓰나 | 확인 단계 | branch 제한 | 수준 |
|---|---|---|---|---|
| 내장 GitHub integration | 쓰지 못한다 | 해당 없음 | 해당 없음 | 1차 |
| GitHub MCP connector | 파일 생성, 수정, 삭제, 여러 파일 commit, branch, PR | tool마다 Always allow, Needs approval, Blocked. unified Claude의 Auto mode에서는 Needs approval도 검사가 막지 않으면 실행 | GitHub token 권한과 branch protection이 정한다 | 1차 |
| 새 project(beta)의 cloud thread | clone한 repo에 commit, push, PR | thread는 가능하면 Auto mode로 돈다. repo의 permission rule을 읽지 않는다 | 새 branch에서 일한다. proxy는 branch 삭제와 tag push만 막는다 | 1차 |
| Claude desktop app의 연결 folder | 로컬 파일을 고친다. commit과 push는 사용자 몫 | Cowork 승인 설정, 삭제는 묻는다 | 해당 없음 | 1차 |

### 2.1 GitHub MCP connector

claude.com 문서는 tool 호출 승인을 이렇게 적는다([connector 시작 문서][cd-conn-start], 1차). "Claude can ask for your approval before it uses one of the connector's tools. Select **Allow once** to continue, or **Always allow** to skip the prompt for that tool from now on." connector 페이지에서 tool마다 **Always allow**, **Needs approval**, **Blocked**를 정한다.

unified Claude의 Auto mode는 이 승인을 건너뛸 수 있다([unified 문서][cd-cowork], 1차).

> Connector tools set to **Needs approval** can run without asking unless a check flags the action.

같은 문서는 tool을 **Always ask**로 두면 "Claude is built to ask before each use of the tool"이라고 적지만, 모든 계정에 이 선택지가 있지는 않다고 덧붙인다. 그러므로 chat이 상태 파일을 고치지 못하게 하려면 쓰기 tool을 **Blocked**로 두거나 `X-MCP-Readonly` header를 쓰는 편이 확실하다(추론).

`create_or_update_file`과 `push_files`는 `branch`를 필수 인자로 받는다([github-mcp-server README][gh-mcp], 1차). 어느 branch에 쓸 수 있는지는 GitHub 쪽 권한이 정한다. Anthropic 문서는 이 connector에 branch 제한을 따로 두지 않는다(추론).

### 2.2 새 project(beta)의 cloud thread

Claude Code 문서가 적은 기본 동작은 이렇다([Projects 문서][cc-projects], 1차).

- **Branch**: "works on a new branch, started from the repository's default branch."
- **Pull request**: "opens one when you ask, and can open one on its own for a bug fix or another concrete change."
- **PR을 연 뒤**: auto-fix를 켜고 CI 실패와 review comment를 고쳐 push한다.
- **승인**: "Threads run in auto mode when it's available, so most tool calls run without asking you. Cloud threads don't read permission rules from a repository's `.claude/settings.json`"

cloud thread는 cloud session이므로 Anthropic 관리 환경의 GitHub proxy를 거친다. proxy의 push 제한은 다음과 같다([cloud 환경 문서][cc-cloud-env], 1차).

> the proxy rejects branch deletions and pushes of anything other than a branch, such as a tag. It doesn't limit which branches a push can update.

default branch에 직접 push하는 일을 막으려면 GitHub의 branch protection이나 ruleset을 써야 한다.

### 2.3 Claude desktop app의 연결 folder

unified Claude에서 Claude는 연결한 folder의 파일을 읽고 쓴다(6절). git 작업은 사용자가 해야 한다. Cowork 문서는 VM 안에서 `git push`를 막고 "To publish or push, use a terminal on your own computer."라고 적는다([Cowork network 문서][cd-cowork-net], 1차).

## 3. Claude Code on the web과 claude.ai chat

### 3.1 cloud session이 repo를 다루는 방식

cloud session은 repo를 Anthropic이 관리하는 VM에 clone하고, 작업 뒤 branch를 GitHub에 push한다([cloud 시작 문서][cc-web-qs], 1차). "when Claude reaches a stopping point, it pushes its branch to GitHub. You review the diff, leave inline comments, create a PR, or send another message to keep going." web, mobile app의 Code tab, desktop app, `claude --cloud`에서 시작할 수 있다.

GitHub 연결 방법은 둘이다([cloud 문서][cc-web], 1차).

| 방법 | 닿는 repo |
|---|---|
| Claude GitHub App | 모든 public repo, 그리고 App을 설치한 private repo |
| `/web-setup` | 로컬 `gh` token이 닿는 모든 repo. App 설치 없이도 된다 |

- 자격 증명은 VM에 들어가지 않고 GitHub proxy가 바꿔 끼운다. proxy는 "serves GitHub API requests for the repositories attached to the session"이다.
- 내장 GitHub tool로 issue와 PR을 읽고 diff를 가져올 수 있다. `gh api`의 REST 호출은 되지만 GraphQL은 막혀서 `gh pr`, `gh issue`는 403을 받는다([cloud 환경 문서][cc-cloud-env], 1차).
- permission mode는 Accept edits, Plan, Auto만 있고 Manual과 Bypass는 없다([cloud 시작 문서][cc-web-qs], 1차).
- clone에는 repo의 `CLAUDE.md`, `.claude/rules/`, `.claude/skills/` 등이 함께 오지만, 사용자의 `~/.claude/CLAUDE.md`는 오지 않는다([cloud 환경 문서][cc-cloud-env], 1차).

### 3.2 GitHub remote가 꼭 있어야 하나

web과 mobile에서 시작하는 cloud session은 GitHub repo를 고르는 방식이므로 GitHub가 필요하다. 문서의 비교표는 cloud session의 "Requires GitHub" 칸을 "Yes for a GitHub repository, unless `--cloud` bundles your local repo"로 적는다([cloud 시작 문서][cc-web-qs], 1차).

terminal의 `claude --cloud`는 로컬 repo를 bundle로 올릴 수 있다([cloud 문서][cc-web], 1차). "For example, it uploads a repository that has no git remote". 조건은 다음과 같다.

- "For a full clone, the bundle includes your repository history across all branches, plus uncommitted changes to tracked files."
- 100MB 미만이어야 하고, 넘으면 현재 branch만, 그다음 history 없는 snapshot으로 물러난다.
- untracked 파일은 빠진다.
- "Sessions created from a bundle can push back to a GitHub remote only when your GitHub connection has push access to that repository"
- GitLab 같은 다른 호스트로는 "the session can't push results back to that remote"이다.

remote가 없는 repo에서 bundle로 시작한 cloud session의 결과를 로컬로 되돌리는 방법은 문서에서 찾지 못했다. `--teleport`는 cloud session의 branch가 remote에 push되어 있어야 branch까지 가져온다고 적혀 있다.

### 3.3 chat과의 차이

| | cloud session | claude.ai chat |
|---|---|---|
| repo를 얻는 방식 | VM에 clone | 고른 파일 내용, 또는 connector가 돌려주는 API 응답 |
| git 명령 | 돌릴 수 있다 | 내장 integration에는 없다 |
| 쓰기 | branch push, PR | GitHub MCP connector나 새 project의 thread로만 |
| 자동으로 읽는 repo 파일 | `CLAUDE.md`, rules 등(4절) | 이름으로 읽는 파일은 없다. 사용자가 고른 것만 |
| GitHub 필요 | web과 mobile에서는 필요. `--cloud` bundle은 예외 | 내장 integration과 connector는 필요. upload와 desktop folder는 불필요 |

## 4. Claude Code가 자동으로 읽는 파일

### 4.1 session 시작 때

memory 문서([memory 문서][cc-memory], 1차)가 적는 시작 시점의 파일은 다음과 같다.

| 파일 | 위치 | 언제 |
|---|---|---|
| managed `CLAUDE.md` | macOS는 `/Library/Application Support/ClaudeCode/CLAUDE.md` | 시작 때 |
| user `CLAUDE.md` | `~/.claude/CLAUDE.md` | 시작 때 |
| project `CLAUDE.md` | `./CLAUDE.md` 또는 `./.claude/CLAUDE.md` | 시작 때 |
| local `CLAUDE.local.md` | `./CLAUDE.local.md` | 시작 때, 같은 디렉터리의 `CLAUDE.md` 뒤 |
| rules | `.claude/rules/*.md`, `~/.claude/rules/*.md` | `paths`가 없으면 시작 때, 있으면 맞는 파일을 다룰 때 |
| `AGENTS.md`, `.claude/AGENTS.md` | 작업 디렉터리와 그 위 | 기본 설정에서 `CLAUDE.md`류 파일이 없을 때만 시작 때 |
| `MEMORY.md` | `~/.claude/projects/<project>/memory/` | auto memory가 켜져 있으면 시작 때 |

- 작업 디렉터리와 그 위 디렉터리의 `CLAUDE.md`와 `CLAUDE.local.md`를 모두 이어 붙인다. filesystem root는 건너뛴다.
- 하위 디렉터리의 `CLAUDE.md`는 "Claude Code loads each one once Claude reads, writes, or edits another file in that subdirectory."
- `@path` import는 "Imported files can recursively import other files, with a maximum depth of four hops." 작업 디렉터리 밖을 가리키는 import는 처음에 승인 dialog가 뜬다. backtick 안의 `@path`는 import하지 않는다.
- block 단위 HTML 주석은 context에 넣기 전에 지운다.
- "CLAUDE.md content is delivered as a user message after the system prompt, not as part of the system prompt itself."

`AGENTS.md` 규칙은 이렇다. "By default, Claude reads `AGENTS.md` only when you have no `CLAUDE.md` in your working directory or above it." 이 검사에서 `CLAUDE.local.md`도 `CLAUDE.md`로 친다. `~/.claude/CLAUDE.md`, managed `CLAUDE.md`, `.claude/rules/`는 치지 않는다. "Reading `AGENTS.md` directly requires Claude Code v2.1.277 or later." `/config`의 **Project instructions**를 `claude-md-and-agents-md`로 바꾸면 둘 다 읽는다. `AGENTS.local.md`, `AGENTS.override.md`, `.agents/` 아래 파일은 읽지 않는다. 다른 도구와 한 파일을 나누는 공식 방법으로 문서는 `CLAUDE.md`에 `@AGENTS.md` import를 두거나 symlink를 거는 방법을 든다.

git도 시작 때 들어간다([settings reference][cc-settings-ref], 1차).

> The snapshot holds the current branch, the main branch, `git status` output, and recent commits. Claude Code reads it when a conversation starts.

`includeGitInstructions`를 `false`로 두면 빠진다. 로컬 Claude Code는 Bash로 `git log`를 언제든 돌릴 수 있다.

### 4.2 크기 제한

| 대상 | 제한 | 출처 |
|---|---|---|
| `CLAUDE.md` 권장 길이 | "target under 200 lines per CLAUDE.md file" | [memory 문서][cc-memory] |
| `CLAUDE.md` 상한 | "Claude Code skips a CLAUDE.md file over 4 MiB." | [memory 문서][cc-memory] |
| 시작 때 읽는 파일의 경고 | "With a 200K context window, the warning starts at 40,000 characters per file." 합계 경고도 따로 있다 | [memory 문서][cc-memory] |
| 필요할 때 읽는 파일 | 하위 디렉터리 `CLAUDE.md`, 그 import, `paths` rule은 200K window에서 40,000자, 1M window에서 Opus 4.6과 Sonnet 4.6은 200,000자, 그 뒤 모델은 150,000자를 넘으면 앞부분만 받는다 | [memory 문서][cc-memory] |
| `MEMORY.md` | "the first 200 lines or 25KB of `MEMORY.md`, whichever comes first, load at session start." | [memory 문서][cc-memory] |
| `@path` import | 네 단계까지. import해도 context 비용은 줄지 않는다 | [memory 문서][cc-memory] |

### 4.3 auto memory

- `MEMORY.md`는 색인이고 주제별 파일은 시작 때 읽지 않는다. Claude가 필요할 때 연다.
- "Auto memory is machine-local. All worktrees and subdirectories within the same git repository share one auto memory directory. Files are not shared across machines or cloud environments."
- Claude가 저장하는 네 종류 가운데 `project`는 "ongoing work, deadlines, and decisions that Claude can't derive from the code or git history"다. 문서는 Claude가 "anything it can derive from the codebase"는 건너뛴다고 적는다.
- `MEMORY.md`가 한도를 넘으면 쓰기는 성공하지만 Claude에게 색인을 다시 쓰라는 오류를 돌려준다. 한도 밖 내용은 다음 load에서 빠진다.
- `/compact` 뒤에도 project root의 `CLAUDE.md`와 auto memory는 디스크에서 다시 읽는다([context window 문서][cc-context], 1차).

### 4.4 cloud session과 새 project의 thread

- cloud session: repo의 `CLAUDE.md`와 `.claude/rules/`는 clone에 들어 있으므로 읽는다. `~/.claude/CLAUDE.md`는 없다([cloud 환경 문서][cc-cloud-env], 1차). auto memory는 기기 밖으로 나가지 않으므로 로컬 `MEMORY.md`도 없다([memory 문서][cc-memory], 1차).
- 새 project의 cloud thread: "`CLAUDE.md`, `.claude/CLAUDE.md`, and `.claude/rules/` at the repository root"를 시작 때 읽는다. project memory는 로컬 auto memory와 별개이며 "Every cloud thread reads the index file `MEMORY.md` when it starts"다([Projects 문서][cc-projects], 1차).
- 두 문서 모두 cloud에서 `AGENTS.md`를 읽는지는 말하지 않는다.

## 5. claude.ai Projects

### 5.1 classic project

| 항목 | 문서가 말하는 것 | 수준 |
|---|---|---|
| project instructions | 모든 대화에 쓰이는 지시문이다. 길이 제한 숫자는 공개 문서에서 찾지 못했다. 짧게 쓰라는 권고만 있다 | 1차, 숫자는 확인 못함 |
| project knowledge 용량 | context window가 한도다. 유료 plan은 "Claude seamlessly enables RAG mode to expand capacity by up to 10x" | 1차 |
| RAG 동작 | "Instead of loading all project content into memory at once, Claude intelligently searches and retrieves only the most relevant information" | 1차 |
| 파일 | 하나에 30MB, 개수 제한 없음, 합계는 context window 안 | 1차 |
| GitHub | knowledge에 GitHub 파일을 넣을 수 있다. 공유하지 않은 private project에서만. 수동 Sync | 1차 |
| 대화 사이 공유 | "Context is not shared across chats within a project unless the information is added into the project knowledge base." | 1차 |
| memory | project마다 memory가 따로 있다 | 1차 |

context window 크기는 모델마다 다르다. 유료 plan chat 표는 Opus 5.5를 1M token으로 적고, 표에 없는 모델은 200K라고 적는다([context window 문서][sc-ctx], 1차). 2024-06-25 발표문은 "Each project includes a 200K context window"라고 했지만 지금 표와 다르다([Projects 발표][an-projects], 1차, 옛 자료).

### 5.2 새 project(beta)

| 항목 | 내용 |
|---|---|
| project instructions | "Text sent to each new thread and to Claude in the project conversation, up to 16,000 characters." |
| project memory | Claude가 쓰는 파일들이다. cloud thread는 시작 때 `MEMORY.md`를 읽는다 |
| repo | 추가한 repo를 cloud thread마다 clone하고 그 `CLAUDE.md`를 읽는다. github.com, Claude GitHub App 설치, push 권한이 필요하다 |
| 파일 upload | 한 번에 1,000개와 2GB까지, 파일 하나 480MB까지. folder와 Google Drive folder는 합쳐 10개까지 |
| upload 갱신 | "uploads are copies, so a change you make on your computer afterward doesn't reach the project until you upload the file again" |
| 공유 | "A project belongs to one user. You can't share a project with another user." |

모두 [Projects 문서][cc-projects](1차)에서 가져왔다.

## 6. remote 없는 로컬 repo를 claude.ai가 읽는 방법

### 6.1 Claude desktop app의 folder 연결

unified Claude에서는 작업이 cloud에서 돈다([Cowork 기기 문서][cd-cowork-surf], 1차).

> Where chat and Cowork are combined, tasks you start in a conversation run in the cloud on every device. There's no setting to choose where a task runs on Pro, Max, and Ultra plans.

로컬 파일은 desktop app을 거쳐 닿는다.

> **Local files**: Claude reads and writes files in folders you've connected on your computer. A session in the cloud reaches these files only while the desktop app is open, only for folders you've connected, and with the permissions you've already set.

같은 문서의 기기 비교표는 "Local file access"를 web과 mobile에도 표시하고, 주석으로 "Works through Claude Desktop, which has to be open on your computer."라고 적는다. 그러므로 desktop app이 켜져 있으면 web과 mobile의 대화도 연결 folder의 파일을 읽는다(1차).

파일이 다뤄지는 방식은 이렇다.

- "When a task needs a file in the cloud, Claude fetches a copy of just that file."
- "If the app is closed, the task keeps running but can't reach your local files."
- 안전 문서: "Because sessions run on Anthropic's servers, the work Claude does there, including any local files it opens through the desktop app, is processed on Anthropic's servers rather than staying on your computer."([Cowork 안전 문서][cd-cowork-safety], 1차)

`git log`를 돌릴 수 있는지는 문서가 말하지 않는다. shell 명령은 cloud에서 돌고 로컬 파일은 하나씩 사본으로 온다고 적혀 있으므로, `.git` 디렉터리 전체가 필요한 `git log`는 이 길로 되지 않을 가능성이 크다(추론). 같은 문서는 "For new tasks that run only on your computer, use Claude Code in the desktop app."이라고 적는다.

**정정(2026-12-17):** 6.1절의 추론은 틀렸다. 사용자가 claude.ai 대화의 tool 단계에서, claude.ai가 연결 folder에서 git 명령을 실행한 것을 확인했다. 그 대화는 `STATUS.md`에 없는 commit과 아직 commit되지 않은 `STATUS.md` 수정을 정확히 말했다. 명령은 Mac에서 Claude desktop app이 띄운 Linux VM 안에서 돌았다. Mac의 VM 프로세스가 `~/Library/Application Support/Claude/vm_bundles/claudevm.bundle`의 disk image를 열고 있었다. 연결 folder는 이 VM에 `coworkd`의 FUSE로 읽기와 쓰기가 되게(`rw`) mount되어 있었고, VM에서 돌린 `git status`가 Mac에 있는 `.git/index`를 고쳤다. 이 관찰은 6.1절 첫머리에 인용한 "tasks you start in a conversation run in the cloud"와 맞지 않는다(ADR 0183).

옛 방식, 즉 내 컴퓨터에서 도는 Cowork task는 shell 명령을 로컬 VM에서 돌린다([Cowork network 문서][cd-cowork-net], 1차). Cowork project 문서는 "You can't make hard links in a folder connected to a Cowork session, so `ln` without `-s`, `cp -l`, and `git clone --local` fail there."라고 적는다([Cowork project 문서][cd-cowork-proj], 1차). 연결 folder에서 git 명령이 돈다는 전제로 읽히지만, `git log`를 직접 언급하지는 않는다(추론). Pro, Max, Ultra에서는 이 방식으로 새 task를 시작할 수 없다. Cowork project 문서의 "Projects live on your computer."와 기기 문서의 "if you created a project from a folder on your computer, it moves to your Claude account automatically"는 서로 다른 시기의 동작을 적은 것으로 보인다(추론).

### 6.2 desktop extension과 로컬 MCP server

- **desktop extension**: MCPB로 묶은 로컬 MCP server이며 desktop app 안에서 돈다. 문서 표의 "Works in" 칸은 "The Claude desktop app, signed in to claude.ai"다([custom connector 문서][cd-custom], 1차). connector 시작 문서는 mobile app이 "remote connectors"만 쓴다고 적는다([connector 시작 문서][cd-conn-start], 1차). 기기 문서는 cloud task가 desktop app을 통해 닿는 것에 "Local connectors"를 넣는다. 그러나 web이나 mobile 대화에서 desktop extension의 tool을 부를 수 있다고 명시하지는 않는다.
- **`claude_desktop_config.json`의 로컬 MCP server**: support 문서 원문은 이렇다([remote MCP 안내][sc-remote-mcp], 1차).

  > Local MCP servers configured in Claude Desktop via claude_desktop_config.json are a separate mechanism and do use your local network. They aren't available in claude.ai or in Cowork sessions that run in the cloud; a Cowork session running locally on your device can use them.

- **git을 다루는 MCP server**: MCP steering group이 관리하는 reference server 가운데 Filesystem은 파일 읽기와 쓰기를, Git은 `git_log`, `git_diff`, `git_show`, `git_status`를 제공한다([MCP servers README][mcp-servers], [Git server README][mcp-git], 1차). README는 Claude Desktop의 `claude_desktop_config.json`에 넣는 설정 예를 보여 준다. 그러나 README가 스스로 "not as production-ready solutions"라고 적고, 위 support 문서대로라면 이 방식은 claude.ai나 cloud task에서 쓸 수 없다. 이 server는 Anthropic 제품 문서가 아니라 MCP 프로젝트의 자료다.

### 6.3 Claude Code를 거치는 길

| 길 | claude.ai의 어디서 | git history | 조건 | 수준 |
|---|---|---|---|---|
| Remote Control | claude.ai/code, mobile app의 Code tab | Mac의 Claude Code가 git을 돌린다 | Mac이 켜져 있고 `claude remote-control`이나 desktop app이 돌고 있어야 한다 | 1차, git은 추론 |
| 새 project(beta)의 "Work locally" thread | project 대화(chat, Cowork, Claude Code에 배포 중) | 같음 | desktop app의 "Let your phone and claude.ai start sessions here" 또는 `claude remote-control`. Claude Code v2.1.302 이상 | 1차, git은 추론 |
| cloud session에 내 컴퓨터 folder 연결 | claude.ai/code의 cloud session | Mac에서 명령을 돌릴 수 있다 | Pro, Max, Ultra, 직접 시작한 session, Claude Desktop v5.11492.5 이상 | 1차, git은 추론 |
| `claude --cloud` bundle | 이후 claude.ai/code에서 진행 | full clone이면 history 포함 | terminal에서 시작, 100MB 미만, 결과를 GitHub 아닌 곳으로 push 못함 | 1차 |

Remote Control 문서의 원문은 "Remote Control connects claude.ai/code or the Claude app for iOS and Android to a Claude Code session running on your machine."이고, "The web and mobile interfaces are a window into that local session, so your computer has to stay on and the `claude` process has to keep running."이다([Remote Control 문서][cc-rc], 1차). 이것은 claude.ai/code 화면이지 chat 화면이 아니다.

새 project의 로컬 thread는 "Starts with the project's instructions, but not with its memory files loaded"이고 "Runs only while that computer is awake with Remote Control turned on"이다([Projects 문서][cc-projects], 1차). 새 project 대화는 chat에서도 열리므로, chat 쪽 대화가 Mac의 로컬 repo를 보는 문서화된 길은 이것 하나다. 다만 일은 Claude Code thread가 하고 project 대화는 그 보고를 받는다(추론).

cloud session의 folder 연결은 "Connect your Mac or Linux computer to a cloud session so Claude can use tools and files that are only on that computer."이다([cloud 문서][cc-web], 1차).

### 6.4 그 밖의 길

- 파일 upload와 새 project의 folder upload는 사본이라 바뀐 내용을 다시 올려야 한다(1.4, 5.2).
- 이 문서가 확인한 범위에서, Mac의 로컬 repo를 desktop app이 꺼진 상태에서 claude.ai가 읽는 길은 없다(추론).

## 7. 결정에 주는 함의

이 절은 모두 추론이다. Claude Code가 상태 파일을 주로 쓰고 claude.ai가 주로 읽는 구성을 전제로 한다.

### 7.1 chat은 읽기만 할지

- chat이 repo에 쓰는 길은 모두 GitHub를 거친다(2절). remote가 없는 repo에는 desktop folder 연결로 파일만 고칠 수 있고 commit은 사람이 해야 한다. 두 경우를 한 규칙으로 덮는 쓰기 경로는 없다.
- 쓰기를 열면 chat이 `main` 같은 branch에 직접 commit할 수 있다. GitHub MCP connector와 proxy 모두 branch를 제한하지 않고, unified Claude의 Auto mode는 Needs approval tool도 묻지 않고 실행할 수 있다.
- 그러므로 chat은 읽기 전용으로 두고, 고칠 내용은 사람이 Claude Code에 넘기는 쪽이 문서상 위험이 적다. 읽기 전용을 강제하려면 GitHub connector의 쓰기 tool을 **Blocked**로 두거나 `X-MCP-Readonly` header를 쓴다.

### 7.2 파일 이름

- Claude Code가 이름만으로 시작 때 읽는 것은 `CLAUDE.md`, `.claude/CLAUDE.md`, `CLAUDE.local.md`, rules, 그리고 `CLAUDE.md`류가 없을 때의 `AGENTS.md`다. 다른 이름의 상태 파일은 `CLAUDE.md`에 `@path` import를 두어야 매 session에 들어간다. import는 context 비용을 줄이지 않으므로 상태 파일은 짧아야 한다.
- 상태 파일 자체를 `CLAUDE.md`로 하면 지시문과 상태가 한 파일에 섞이고, Claude Code 문서가 권하는 200줄 목표에 상태 기록이 함께 들어간다. 별도 이름에 import를 거는 편이 역할을 나눈다.
- claude.ai chat은 어떤 이름도 자동으로 읽지 않는다. 사용자가 고르거나, project knowledge에 넣거나, connector와 desktop folder로 Claude가 찾아 읽는다. 이름은 chat에게 "찾기 쉬운 이름"이면 충분하다.
- Claude Code의 auto memory `project` 메모와 상태 파일은 내용이 겹칠 수 있다. auto memory는 기기 밖으로 나가지 않으므로 다른 agent에게 보이지 않는다.

### 7.3 "지난 일은 git history에 있다"

- Claude Code는 로컬과 cloud 모두 git을 쓸 수 있고, 시작 때 최근 commit 목록도 받는다.
- claude.ai chat은 내장 GitHub integration, upload, desktop folder 연결로는 git history를 보지 못한다. GitHub MCP connector는 GitHub remote가 있는 repo에서만 history를 준다. 이 가운데 desktop folder 연결은 틀렸다. 6.1절의 정정을 본다.
- 그러므로 이 문장은 Claude Code 독자에게만 맞다. chat이 주 독자라면 최근 진행과 현재 상태를 파일 안에 직접 적어야 하고, "더 오래된 일은 git history에 있다"는 문장은 Claude Code를 위한 안내로 한정해 쓰는 편이 정확하다.

## 확인하지 못한 것

- chat에서 **Add from GitHub**로 repo URL을 넣은 뒤 Claude가 그 repo를 어떤 tool로, 어느 시점에 읽는지.
- 내장 GitHub integration이 mobile app에서 동작하는지. project knowledge로 들어간 GitHub 파일이 mobile에서 보이는지.
- 내장 GitHub integration에서 branch를 고를 수 있는지. 문서는 "on a specific branch"와 "Branch content"라고만 적는다.
- GitHub에서 가져온 project knowledge에도 RAG가 적용되는지.
- classic project instructions의 길이 제한 숫자.
- cloud session과 새 project thread의 clone 깊이. shallow clone이면 `git log`가 짧다.
- cloud session과 새 project thread가 `AGENTS.md`를 읽는지.
- chat의 code execution sandbox에서 `git clone`이 실제로 되는지. 문서는 package manager 목록에 GitHub를 넣었을 뿐 git 동작을 적지 않는다. 개인 plan의 기본 network 설정 이름도 문서마다 다르다.
- unified Claude의 cloud task가 desktop app으로 연결 folder의 `.git`을 다룰 수 있는지, 즉 `git log`가 되는지.
- web과 mobile 대화에서 desktop extension의 tool을 부를 수 있는지.
- remote가 없는 repo에서 `claude --cloud` bundle로 시작한 cloud session의 결과를 로컬로 되돌리는 공식 방법.
- 위 항목은 직접 실험하지 않았다. 이 조사는 문서만 읽었다.

## 참고 자료

모든 페이지는 2026-12-16에 열었다. support.claude.com 문서 뒤의 날짜는 페이지 안 `dateModified` 값이다.

### claude.ai chat, Projects, connector

- [sc-github] Claude Help Center, "Use the GitHub integration". 수정 2026-12-01.
- [cd-github] Claude 문서, "GitHub integration".
- [sc-connectors] Claude Help Center, "Use connectors to extend Claude's capabilities". 수정 2026-12-15.
- [sc-remote-mcp] Claude Help Center, "Get started with custom connectors using remote MCP". 수정 2026-12-15.
- [cd-custom] Claude 문서, "Add a connector that isn't in the directory".
- [cd-conn-start] Claude 문서, "Get started with connectors".
- [sc-upload] Claude Help Center, "Upload files to Claude". 수정 2026-12-08.
- [sc-files] Claude Help Center, "Create and edit files with Claude". 수정 2026-12-11.
- [sc-projects] Claude Help Center, "What are projects?". 수정 2026-12-09.
- [sc-manage-projects] Claude Help Center, "How can I create and manage projects?". 수정 2026-12-11.
- [sc-rag] Claude Help Center, "Retrieval augmented generation (RAG) for projects". 수정 2026-10-30.
- [sc-ctx] Claude Help Center, "How large is the context window on paid Claude plans?". 수정 2026-12-08.
- [an-projects] Anthropic, "Collaborate with Claude on Projects", 2024-06-25.
- [sc-unified] Claude Help Center, "Claude Cowork and chat are one Claude". 수정 2026-12-15.
- [cd-cowork] Claude 문서, "Claude Cowork and chat in one conversation".
- [cd-cowork-surf] Claude 문서, "Use Cowork on web, desktop, and mobile".
- [cd-cowork-net] Claude 문서, "Network access for shell commands".
- [cd-cowork-proj] Claude 문서, "Organize work with projects" (Cowork).
- [cd-cowork-safety] Claude 문서, "Use Cowork safely".
- [sc-install-desktop] Claude Help Center, "Install Claude Desktop". 수정 2026-12-15.

### Claude Code

- [cc-memory] Claude Code 문서, "How Claude remembers your project".
- [cc-settings-ref] Claude Code 문서, settings reference, `includeGitInstructions` 절.
- [cc-context] Claude Code 문서, "Explore the context window".
- [cc-web] Claude Code 문서, "Use Claude Code in the cloud".
- [cc-web-qs] Claude Code 문서, "Get started with Claude Code in the cloud".
- [cc-cloud-env] Claude Code 문서, "Configure cloud environments".
- [cc-projects] Claude Code 문서, "Let Claude coordinate ongoing work with Projects".
- [cc-rc] Claude Code 문서, "Continue local sessions from any device with Remote Control".
- [cc-mobile] Claude Code 문서, "Claude Code on mobile".
- [sc-cloud] Claude Help Center, "Use Claude Code in the cloud". 수정 2026-10-27.

### Anthropic 밖의 1차 자료

- [gh-mcp] GitHub, github-mcp-server README, commit `c3201da4a4d9f16e7fb7a2adaa8a9210a24de857`.
- [mcp-servers] Model Context Protocol, servers README, commit `172e0d52ae4add9ce7bbade3bfa842fce34157ce`.
- [mcp-git] Model Context Protocol, Git server README, 같은 commit.

[sc-github]: https://support.claude.com/en/articles/10167454-use-the-github-integration
[cd-github]: https://claude.com/docs/connectors/github/index
[sc-connectors]: https://support.claude.com/en/articles/11176164-use-connectors-to-extend-claude-s-capabilities
[sc-remote-mcp]: https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp
[cd-custom]: https://claude.com/docs/connectors/custom/add-unlisted
[cd-conn-start]: https://claude.com/docs/connectors/getting-started
[sc-upload]: https://support.claude.com/en/articles/8241126-uploading-files-to-claude
[sc-files]: https://support.claude.com/en/articles/12111783-create-and-edit-files-with-claude
[sc-projects]: https://support.claude.com/en/articles/9517075-what-are-projects
[sc-manage-projects]: https://support.claude.com/en/articles/9519177-how-can-i-create-and-manage-projects
[sc-rag]: https://support.claude.com/en/articles/11473015-retrieval-augmented-generation-rag-for-projects
[sc-ctx]: https://support.claude.com/en/articles/8606394-how-large-is-the-context-window-on-paid-claude-plans
[an-projects]: https://www.anthropic.com/news/projects
[sc-unified]: https://support.claude.com/en/articles/16761823-claude-cowork-and-chat-are-one-claude
[cd-cowork]: https://claude.com/docs/cowork/overview
[cd-cowork-surf]: https://claude.com/docs/cowork/surfaces
[cd-cowork-net]: https://claude.com/docs/cowork/guide/network-access
[cd-cowork-proj]: https://claude.com/docs/cowork/guide/projects
[cd-cowork-safety]: https://claude.com/docs/cowork/safety
[sc-install-desktop]: https://support.claude.com/en/articles/10065433-install-claude-desktop
[cc-memory]: https://code.claude.com/docs/en/memory
[cc-settings-ref]: https://code.claude.com/docs/en/settings-reference#includegitinstructions
[cc-context]: https://code.claude.com/docs/en/context-window
[cc-web]: https://code.claude.com/docs/en/claude-code-on-the-web
[cc-web-qs]: https://code.claude.com/docs/en/web-quickstart
[cc-cloud-env]: https://code.claude.com/docs/en/cloud-environments
[cc-projects]: https://code.claude.com/docs/en/claude-projects
[cc-rc]: https://code.claude.com/docs/en/remote-control
[cc-mobile]: https://code.claude.com/docs/en/mobile
[sc-cloud]: https://support.claude.com/en/articles/12618689-use-claude-code-in-the-cloud
[gh-mcp]: https://github.com/github/github-mcp-server/blob/c3201da4a4d9f16e7fb7a2adaa8a9210a24de857/README.md
[mcp-servers]: https://github.com/modelcontextprotocol/servers/blob/172e0d52ae4add9ce7bbade3bfa842fce34157ce/README.md
[mcp-git]: https://github.com/modelcontextprotocol/servers/blob/172e0d52ae4add9ce7bbade3bfa842fce34157ce/src/git/README.md
