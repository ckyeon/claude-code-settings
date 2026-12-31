# 0230 — 2026-12-31 herdr TUI용 skill과 hook, agent 여럿을 운영하는 fleet skill을 지운다

skill `herdr`, `herdr-fleet`, `herdr-core-fleet`, `herdr-fleet-common`과 herdr가 `user/shared/settings.json`에 넣은 `SessionStart` hook을 지운다. 사용자는 이제 어느 Mac에서도 herdr TUI를 쓰지 않고, Herdr desktop app에서 `hc`로 agent를 넷 이상 띄울 계획도 거의 없다. app은 매일 쓰므로 `herdr-core` skill은 남긴다.

ADR 0049, 0104, 0120, 0160, 0162, 0172가 정한 것이 여기서 끝난다. ADR 0161에서는 fleet skill을 다룬 부분이, ADR 0051과 ADR 0212에서는 herdr를 다룬 부분이 끝난다. ADR 0159가 미뤘고 ADR 0160이 하지 않기로 했던 TUI용 항목 삭제를 이번에 한다.

hook은 herdr의 명령 `herdr integration uninstall claude`로 지운다. 이 명령은 `settings.json`에서 herdr의 항목만 빼고 `~/.claude/hooks/herdr-agent-state.sh`를 지운다. 실제와 같은 symlink를 둔 임시 홈에서 먼저 돌려 보니 symlink와 나머지 설정은 그대로였다.

## Considered Options

- **`herdr-core-fleet`과 `herdr-fleet-common`을 남기기**: app에서 agent 여럿을 운영하는 절차라서 남길 수도 있었다. 그러나 이 기기에는 2026-11-30의 시험(ADR 0161, ADR 0162) 뒤로 부른 기록이 없고, 남기면 쓰지 않는 description이 모든 세션의 skill 목록에 들어가므로 고르지 않았다. `hc`로 agent를 띄우고 다루는 기본 방법은 `herdr-core`가 읽게 하는 `hc --skill`에 있다.

## Consequences

- 새 Mac에서 herdr 연동을 설치하지 않아도 세션을 시작할 때 hook 오류가 나지 않는다. 남은 hook은 모두 `$HOME`으로 경로를 적으므로, ADR 0104가 적은 절대 경로 문제도 없어진다.
- 다른 Mac에서 이 commit을 받으면 hook 항목이 없어지고, 부르는 곳이 없는 script만 남는다. 그 Mac에서 같은 명령을 실행하면 script도 지워진다.
- herdr TUI를 다시 쓰면 server를 다시 시작했을 때 Claude 세션을 이어서 열어 주지 못한다. hook은 pane에서 어느 Claude 세션이 돌고 있는지를 herdr에 알리는 일만 했다. Herdr desktop app은 hook 없이 Claude Code의 상태를 받으므로 영향이 없다(ADR 0160).
- herdr 프로그램과 실행 중인 server, 그 설정 폴더는 이 repo가 관리하지 않으므로 그대로 남는다. Herdr desktop app은 따로 설치되고 이것들을 쓰지 않는다.
- `track`이 `release`인 항목은 `herdr-core` 하나만 남는다. ADR 0159는 `skills/herdr`를 지우면 `bin/check-integrity`가 `herdr-core`의 문장 하나를 잡을 수 있다고 적었지만, 지운 뒤에 돌려 보니 잡지 않는다.
- `herdr-core`의 description은 내장 subagent보다 `hc`를 먼저 쓰라고 한다. app에서 Claude가 `hc`로 agent를 넷 이상 띄우는 일이 생기면 이제 따를 운영 절차가 없다. ADR 0162가 더 긴 과제로 재야 한다고 적은 규칙 세 개도 재지 않은 채로 끝난다.
- 다시 필요하면 `herdr` skill은 herdrdev/herdr의 `2ecf19a9`에 있는 `skills/herdr`에서, 나머지 세 skill은 이 repo의 commit `3597642`에서 가져온다. hook은 `herdr integration install claude`로 다시 넣는다.
