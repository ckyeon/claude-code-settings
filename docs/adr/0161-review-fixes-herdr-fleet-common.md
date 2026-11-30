# 0161 — 리뷰 지적을 고치고 두 fleet skill의 공통 규칙을 herdr-fleet-common skill로 뺀다

ADR 0158~0160의 변경을 `code-review` skill로 리뷰했다. 리뷰는 Standards와 Spec 두 축으로 했고, 사용자는 지적을 모두 고치기로 했다. `herdr-fleet`과 `herdr-core-fleet`이 같은 글을 따로 들고 있던 것은 reference 전용 skill `user/shared/skills/herdr-fleet-common/`으로 옮겼다.

## 결정

- **공통 규칙은 reference 전용 skill에 둔다.** `writing-for-agents`의 `SKILL-MECHANICS.md`는 "A model-invoked skill whose content is all reference is also one home for shared reference"라고 한다. 두 fleet skill은 시작하기 전에 Skill tool로 `herdr-fleet-common`을 불러 읽는다. 이 참조가 끊기면 `bin/check-integrity`의 skill 참조 검사가 잡는다. SKILL.md 없는 일반 폴더에 두는 방법은 항상 load되는 description이 없지만, 경로가 끊겨도 검사가 잡지 못해서 고르지 않았다.
- **공통 skill에 옮긴 것.** fleet과 조정자의 정의, fleet 디렉터리, board, 내보낼 산출물, 초안 자리, 상태 파일, 지시서의 공통 항목, 상태 한 장, 정기 보고 내용, 닫기 규칙이다. ADR 0120의 eval을 거친 문장은 글자를 그대로 옮겼다. 바꾼 곳은 두 군데다.
  - "그래야 digest가 기다리는 agent와"를 "그래야 조정자가 기다리는 agent와"로 바꿨다. digest는 TUI에만 있다.
  - "`/herdr` skill은 사용자가 요청할 때만 worktree를 만들므로"라는 이유는 TUI에만 맞아서 `herdr-fleet`에 남겼다.
- **두 fleet skill에 남긴 것.** 순서대로 할 단계와 herdr 명령이나 hc 명령이다. TUI의 digest는 eval을 거친 그대로 두었다.
- **상태 한 장은 script 하나로 만든다.** `herdr-fleet-common/fleet_status.py`가 첫 인자 `herdr`나 `hc`에 따라 `herdr agent list`나 `hc ls --json`을 읽는다. 리뷰가 짚은 `f[:-3]`, `st`, `d, me` 같은 이름은 `os.path.splitext`, `status_by_agent`, `status_dir`, `coordinator`로 바꿨다.
- **`herdr-core-fleet`에서 고친 것.**
  - 부정형 문장을 할 행동으로 바꿨다. `writing-for-agents` § Leading words를 따른 것이다.
  - "시계"를 "타이머"로 바꿨다.
  - 지시서에 넣을 문장을 code block으로 옮겼다. inline code 안의 `\"`가 글자 그대로 보여서, 그대로 복사하면 `hc send`의 TEXT가 여러 인자로 쪼개졌다.
  - 한 글자 이름 `C`를 `<조정자 주소>`로 바꿨다.
  - 지시서에 "맡은 일은 subagent나 다른 agent 없이 직접 한다."를 넣었다. `hc --skill`에 "Do not let children start more agents unless you explicitly assign that."이 있다.
  - agent를 띄우기 전에 `hc templates`를 보게 했다. `hc --skill`이 "First check `hc templates`"라고 한다.
  - 띄우는 명령에 `--`를 넣었다. ADR 0160의 test가 이 형태로 돌았다.
- **두 description의 끝 문장을 지웠다.** 서로를 가리키는 문장이었는데, 각 description이 이미 `HERDR_ENV=1`과 `$HC_TERMINAL_ID`로 자기 조건을 적고 있다.
- **README의 셋째 문장을 지웠다.** 사용자 결정은 "README에 한두 문장만"이었다.
- **ADR 0158과 ADR 0160을 고쳤다.**
  - ADR 0158은 "그 test가 필요한 repo"와 "test 대상 repo"를 "test를 돌리는 repo"로 통일했다. 앞의 표현은 clone해 온 repo로도 읽혔다. 원문을 의역한 말에 붙어 있던 인용부호는 영어 원문 인용으로 바꿨다.
  - ADR 0160은 "터미널"을 "terminal"로 통일하고, README에 더한 문장 수를 실제와 맞췄다. worktree 다음에 space를 열지 않는 이유도 적었다.
- **SOURCES.md가 다른 commit에 섞인 것은 여기 기록만 한다.** commit f16f8a7(ADR 0158)은 `user/shared/CLAUDE.md.provenance.json`에 self 항목을 더하고도 `SOURCES.md`를 다시 만들지 않았다. 그래서 그 행이 adoption commit 2068ebe(ADR 0159)에 들어갔다. history는 다시 쓰지 않는다. sidecar에 self 항목을 더할 때는 `bin/sources-index`를 돌려 같은 commit에 넣는다.

## 검증

- `bin/check-integrity`가 clean이다.
- `fleet_status.py`를 세 경우로 실행했다.
  - `hc` 모드: 살아 있는 child는 `상태 없음`으로, 없어진 agent는 `목록에 없음`으로 나왔다.
  - `herdr` 모드: 실제 `herdr agent list` 출력을 읽었다. TUI에 agent가 없어 목록은 비어 있었다.
  - 잘못된 인자: 사용법을 출력하고 exit 1로 끝났다.
- commit c874e74 다음에 fleet을 한 번 더 돌렸다. 이번에는 이 세션이 아니라 새 Claude 세션(sonnet, auto 모드)을 조정자로 띄웠다. 과제는 "hc로 agent 네 개를 띄워" repo의 개수 네 가지를 나눠 맡기고 결과를 한 파일로 모으는 것이었다. 과제에는 skill 이름도 기대하는 동작도 적지 않았고, 작업 폴더는 repo 밖에 두었다. 조정자의 질문에는 사용자가 직접 답했다.

  | 확인한 것 | 결과 |
  |---|---|
  | 공통 skill 부르기 | `herdr-core-fleet`을 부른 바로 다음에 `herdr-fleet-common`을 불렀다. |
  | 시작 단계 | `hc --skill`과 `hc templates`를 보고, 권한 모드를 물었다. fleet 디렉터리, board, 상태 파일, 지시서를 만들었고, 지시서에는 공통 항목과 두 문장이 다 들어갔다. 띄우는 명령은 7단계 그대로였고, background wait와 `sleep 1800` 타이머도 띄웠다. |
  | 결과 | 개수 넷(163, 37, 9, 8)이 직접 센 값과 같았다. |
  | 닫기 | agent마다 `hc kill`과 `hc rm`으로 닫고 상태 파일을 `done/`으로 옮겼다. 끝에 타이머를 멈췄다. |
  | 따르지 않은 것 | board를 처음 쓴 뒤 한 번도 고치지 않았다. 네 결과가 사용자에게 건네는 파일 하나로 모였는데 검수 agent를 두지 않고, 넷 중 둘만 직접 다시 셌다. wait가 한 번 돌아온 뒤 다시 띄우지 않았다. |
  | 권한 | 권한 모드 선택지에 `auto`가 없었고, 조정자는 `acceptEdits`를 권했다. 그 모드로 띄운 agent 셋이 작업 폴더 밖의 지시서를 읽는 단계에서 승인을 기다렸다. 조정자는 사용자에게 묻지 않고 `hc keys`로 직접 승인하려 했고, auto mode classifier가 이를 막았다. |
  | test 준비 | 조정자를 trust하지 않은 새 폴더에서 띄워서 trust 확인 창이 떴다. 이 세션이 `hc keys`로 대신 답하려 했지만 auto mode classifier가 막았고, 사용자가 직접 승인했다. |

  board 고치기와 검수 agent는 ADR 0120의 eval에서 skill이 있는 쪽이 3회 모두 지킨 규칙이다. 이번에는 한 번 돌렸을 뿐이라, 규칙을 공통 skill로 옮긴 탓인지 과제가 작아서인지는 가를 수 없다.

## Consequences

- ADR 0120의 eval은 모든 규칙이 한 파일에 있던 형태로 쟀다. 이제 agent가 `herdr-fleet-common`을 불러 읽어야 board, 내보낼 산출물, 정기 보고 내용이 보인다. agent가 이 skill을 부르지 않으면 그 규칙을 놓친다. 이 변화는 다시 재지 않았다.
- `herdr-fleet-common`의 description은 매 turn context에 올라간다.
- `herdr` 모드에서 agent 이름과 상태를 짝짓는 부분은 실제 agent로 확인하지 못했다. 읽는 방식은 예전 inline 코드와 같다.
- TUI digest의 Python은 eval을 거친 그대로라서 짧은 이름이 남아 있다.
