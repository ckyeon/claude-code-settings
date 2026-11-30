# 0160 — Herdr desktop app에서 agent 여럿을 운영하는 절차를 herdr-core-fleet skill로 둔다

직접 작성한 skill `user/shared/skills/herdr-core-fleet/`을 더했다. Herdr desktop app 안에서 hc로 agent를 셋 넘게 띄울 때 쓴다. TUI용 `herdr-fleet`과 `herdr` skill, herdr session hook은 지우지 않고 지금처럼 `user/shared/`에 둔다.

## 경위

- ADR 0159에서 보류한 inbox 건의의 2단계다. 사용자는 mac의 TUI 설정은 지우지 말고 hc용 fleet을 만들자고 했다.
- 사용자는 처음에 TUI 설정을 app이 안 되는 OS 전용으로 두자고 했다. herdr-app README와 `distribution/install.sh`를 보면 app은 macOS(Apple Silicon), Linux(x86-64와 ARM64, desktop과 Vulkan 필요), Windows x64를 지원한다. 이 repo가 다루는 mac과 linux 중에 app이 안 되는 OS는 없다. 또 skill은 `user/shared/skills` 폴더째 연결되므로 OS별로 나눌 장치도 없다. 그래서 TUI 항목은 옮기지 않았다.

## 결정

- **새 skill로 둔다.** `herdr-fleet`을 hc용으로 바꾸면 TUI에서 fleet을 돌릴 절차가 없어진다. 이름은 upstream skill `herdr-core`와 짝을 맞췄다. 두 skill의 description은 `HERDR_ENV=1`과 `$HC_TERMINAL_ID`로 TUI와 app을 가르고 서로를 가리킨다.
- **ADR 0120의 장치를 대부분 그대로 가져왔다.** board, 상태 파일, 내보낼 산출물과 검수 agent, 초안 자리, 정기 보고, 닫기다. worktree는 `git worktree add`로 만들고 그 자리에서 agent를 띄운다. 건의는 그 다음에 `herdr-app do space.new`로 space를 열자고 했지만 그 단계는 넣지 않았다. `herdr-app --skill`은 space를 사용자에게 바로 보이므로 요청받았을 때만 만들라고 하고, agent는 `hc run --cwd`만으로 그 worktree에서 돈다.
- **digest를 뺐다.** `hc --skill`은 "Never sleep or poll to wait for anything hc runs"라고 한다. 대신 알림을 두 길로 받는다.
  - agent는 상태 파일을 고친 다음 `hc send`로 조정자에게 알린다. blocked는 hc가 note로 조정자의 입력에 넣는다.
  - 보고 없이 끝난 turn은 background로 띄운 `hc wait --children any`로 잡는다.
- **정기 보고의 시계는 background `sleep 1800`이다.** 이전에는 digest Monitor가 만료되는 30분마다 보고했다.
- **지시서는 파일로 쓰고, agent를 띄울 때 그 경로를 첫 과제로 준다.** `hc --skill`은 첫 과제를 `hc run`에 넣으라고 한다. 긴 지시서를 명령 인자로 넣으면 따옴표 처리가 번거롭다.
- **agent의 권한 모드를 사용자에게 묻는다.** ADR 0120이 후속으로 남긴 문제다. 이 기기 settings에는 allow 규칙도 `defaultMode`도 없어서, 기본 모드로 띄운 agent는 첫 Bash 명령이나 첫 파일 수정에서 멈춘다. hc fleet에서는 `hc send`도 Bash 명령이라서 보고부터 막힌다.
- **README에 두 문장을 더했다.** 그 hook은 herdr TUI에만 쓰이고, app에는 hook이 필요 없다. Claude Code가 OSC 7501로 herdr-core에 직접 상태를 알리기 때문이다. 이 세션에서 `hc get`이 hook 없이 `"reported":true`를 보였다.

## 검증

사용자가 고른 방식대로 실제 작은 fleet을 한 번 돌렸다. 조정자는 herdr-core terminal 안의 이 세션이다. skill대로 agent 셋을 띄웠고, 이 repo를 읽기만 하는 과제를 주고 결과는 scratchpad에 쓰게 했다. model은 sonnet이다.

| 확인한 것 | 결과 |
|---|---|
| `hc send` 보고 | auto 모드 agent 둘의 보고가 `<hc from="t1t ft-a">…</hc>` 형태로 조정자의 turn 안에 들어왔다. 보고한 개수(ADR 161개, skill 폴더 36개)는 조정자가 직접 센 값과 같았다. |
| blocked note | manual 모드 agent는 첫 Bash 명령에서 권한을 물었고, hc가 `<hc>t1w ft-c is blocked (permission). See: hc read t1w</hc>`를 조정자의 입력에 넣었다. |
| 보고 없이 끝난 turn | 한 agent에게 상태 파일을 "진행: 진행 중"으로 되돌리고 보고 없이 turn을 끝내게 했다. 입력으로는 아무것도 오지 않았다. background `hc wait --children any`가 `"reason":"children"`, `"status":"done"`으로 돌아왔다. |
| 상태 한 장 | `hc ls --json`의 `name`, `parent`, `status`로 동작했다. 이름이 있는 terminal에만 `name`과 `parent`가 있고, 상태가 없으면 `status`가 빠진다. |
| 닫기 | `hc kill`과 `hc rm`으로 셋을 닫자 남은 child가 없었다. 닫을 때 note는 오지 않았다. |
| 정기 보고의 시계 | background `sleep`(test에서는 120초)이 끝나자 완료 알림이 왔다. |

처음 초안은 agent가 turn을 끝내면 hc가 note를 넣는다고 적었다. 보고 없이 끝난 turn에서 note가 오지 않은 것을 보고 wait 단계를 더했다.

## Consequences

- 검증한 것은 agent 셋으로 몇 분 동안 돌린 fleet이다. 몇 시간짜리 fleet에서 조정자가 wait와 시계를 계속 다시 띄우고 정기 보고를 하는지는 재지 않았다.
- skill이 있을 때와 없을 때를 비교하는 eval은 하지 않았다. 바뀐 점은 대부분 hc가 실제로 어떻게 동작하느냐여서, 명령을 실행하지 않는 dry-run으로는 잴 수 없었다.
- error note와 agent가 스스로 끝났을 때의 note는 보지 못했다.
- `hc wait --timeout 1800`이 실제로 1800초까지 기다리는지는 재지 않았다. test에서는 300초로 띄웠고 child 소식으로 먼저 돌아왔다.
- agent를 이 repo에서 띄우면 이 repo의 SessionStart hook이 child에서도 돈다. test에서 child 화면에 inbox 안내가 나왔지만 해는 없었다.
- inbox 건의는 이것으로 끝냈다. 3단계(TUI 설정 삭제)는 사용자가 TUI 설정을 지우지 않기로 해서 하지 않는다.
