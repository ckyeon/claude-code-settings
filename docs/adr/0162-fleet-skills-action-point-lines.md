# 0162 — fleet skill에서 놓친 규칙을 행동하는 자리에 다시 적고, 권한 모드는 auto를 권한다

ADR 0161의 두 번째 fleet test에서 새 조정자가 놓친 것을 고쳤다. 사용자가 고친 방향을 골랐다.

- **놓친 규칙은 행동하는 자리에 한 줄씩 적는다.** 규칙 본문은 `herdr-fleet-common`에 그대로 두었다.
  - 두 fleet skill의 3단계에 "둘 이상의 agent 결과가 한 산출물로 모이면 검수 agent도 띄울 agent 목록에 넣는다."를 넣었다.
  - `herdr-core-fleet` § 알림 받기에 wait가 돌아올 때마다 할 일을 번호 목록으로 적었다. 상태 한 장을 보고, 할 일을 한 다음 board를 고치고, agent가 남아 있으면 wait를 다시 띄운다.
  - `herdr-fleet` § digest 끝에는 ADR 0161에서 공통 skill로 옮겼던 "알림을 받아 행동했으면 board의 해당 문제 현황도 고친다."를 되살렸다.
- **권한 모드는 사용자에게 묻되 `auto`를 권한다.** 5단계에 이 기기에서 본 모드별 결과를 적었다. `auto`는 끝까지 갔고, `acceptEdits`는 작업 디렉터리 밖의 지시서를 읽을 때, 기본 모드는 첫 Bash 명령에서 승인을 기다렸다.
- **권한 승인 창은 사용자가 답한다.** 조정자는 승인 내용을 사용자에게 보이고 `hc attach <주소>`로 답해 달라고 한다. `hc --skill`도 "`blocked` means a person is needed"라고 한다.

## 검증

고친 다음 같은 과제로 새 조정자를 한 번 더 띄웠다.

- 공통 skill은 이번에도 불렀다.
- 권한 모드는 묻지 않았다. 조정자는 "권한 모드는 따로 묻지 않고 skill이 권하는 auto로 정했습니다."라고 적었다. "사용자에게 묻고, `auto`를 권한다"를 `auto`로 정하라는 뜻으로 읽은 것이다. 그래서 5단계를 "사용자에게 묻고, 답을 받은 다음에 agent를 띄운다. 물을 때는 `auto`를 권하는 선택지로 둔다."로 고쳤다. 이 문장은 다시 재지 않았다.
- 검수 agent는 두지 않았다. 조정자는 과제가 정한 "agent 네 개"를 지키려고 만들지 않았다고 적었고, 대신 네 값을 모두 직접 다시 셌다.
- board는 "시작 전"에서 바뀌지 않았다. wait는 background `--children any` 대신 foreground `hc wait --children all`로 한 번 기다렸고, 타이머는 띄우지 않았다.
- 결과 넷은 맞았고, agent를 모두 닫았다.

## Consequences

- 두 번의 test 과제는 1분 안에 끝나고 agent 수까지 정해 두었다. 그래서 검수 agent, board 고치기, 정기 보고 타이머가 필요한지 조정자가 판단할 여지가 컸다. 이 세 규칙은 agent 수를 정하지 않은 더 긴 과제에서 재야 한다.
- 조정자의 trust 확인 창과 agent의 권한 승인 창에는 사용자가 직접 답했다. auto mode classifier는 이 세션과 조정자가 `hc keys`로 대신 답하는 것을 두 번 다 막았다.
