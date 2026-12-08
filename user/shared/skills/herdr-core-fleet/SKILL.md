---
name: herdr-core-fleet
description: herdr-core fleet, 곧 한 세션이 hc로 agent 여럿을 함께 운영하는 절차. Herdr desktop app 안(`$HC_TERMINAL_ID`가 있음)에서 hc로 agent를 셋 넘게 띄울 때 쓴다.
---

# herdr-core fleet

agent 하나를 띄우고 다루는 명령은 `herdr-core` skill이 읽으라고 하는 `hc --skill`을 따른다. fleet의 공통 규칙은 `herdr-fleet-common` skill에 있고, 이 skill은 그 규칙을 hc로 실행하는 단계를 담는다. 시작하기 전에 Skill tool로 `herdr-fleet-common`을 불러 읽는다. 아래의 "공통 §"은 그 skill의 절이고, `<조정자 주소>`는 조정자 세션의 `$HC_TERMINAL_ID` 값이다.

## 시작할 때

1. 공통 § fleet 디렉터리대로 `fleet/`을 만들고, 그 안에 `briefs/`도 만든다.
2. 공통 § board대로 board를 만든다.
3. 공통 § 내보낼 산출물대로 내보낼 산출물을 정한다. 둘 이상의 agent 결과가 한 산출물로 모이면 검수 agent도 띄울 agent 목록에 넣는다.
4. 공통 § 초안 자리대로 초안 자리를 정한다. worktree를 물을 때 그 위치도 함께 묻는다. 사용자가 원하면 agent마다 `git worktree add <위치> -b <그 agent의 branch>`로 worktree를 만들고, 그 worktree를 작업 디렉터리로 주어 agent를 띄운다.
5. agent의 권한 모드를 사용자에게 묻고, 답을 받은 다음에 agent를 띄운다. 물을 때는 `auto`를 권하는 선택지로 둔다. 권한 모드는 `claude --permission-mode`로 정한다. 이 기기에서 fleet을 돌려 본 결과는 다음과 같다.
   - `auto`: agent가 승인을 기다리지 않고 끝까지 갔다.
   - `acceptEdits`: 파일 수정만 자동으로 승인되어, agent가 작업 디렉터리 밖의 지시서를 읽을 때 승인을 기다렸다.
   - 기본 모드(`manual`): agent가 첫 Bash 명령에서 승인을 기다렸다.
6. 지시서를 agent마다 `$F/briefs/<이름>.md`에 쓴다. 공통 § 지시서의 항목과 조정자 주소를 적고, 다음 두 문장도 넣는다.

   ```
   진행이 끝남이 되거나, 막힌 것이나 요청이 생기면 상태 파일을 먼저 고친 다음 hc send <조정자 주소> "<이름>: <바뀐 줄>"로 알린다. 긴 내용은 파일에 쓰고 그 경로를 보낸다.
   맡은 일은 subagent나 다른 agent 없이 직접 한다.
   ```

7. `hc templates`를 본다. 맡길 일에 맞는 template이 있으면 `hc --skill`대로 그 template으로 띄우고, 과제는 지시서 경로로 준다. template으로 띄우면 권한 모드는 template의 `command`가 정하므로, 5단계에서 그 모드를 사용자에게 알린다. 맞는 template이 없으면 agent마다 다음 명령으로 띄운다.

   ```bash
   hc run --bg --name <이름> --cwd <작업 디렉터리> -- claude --permission-mode <모드> "$F/briefs/<이름>.md를 읽고 그대로 따른다."
   ```

8. § 알림 받기의 wait와 § 정기 보고의 타이머를 띄운다.

모든 agent를 띄웠고 wait와 타이머가 떠 있으면 시작이 끝난다.

## 알림 받기

조정자는 hc가 입력으로 넣는 알림과 wait가 돌려주는 소식을 받아 움직인다.

- **입력으로 오는 것.** agent가 `hc send`로 보낸 알림은 `<hc from="<주소> <이름>">`으로 감싸여 조정자의 입력으로 들어온다. agent가 blocked가 되면 hc가 `<hc><주소> <이름> is blocked (permission). See: hc read <주소></hc>` 같은 note를 넣는다. blocked와 error는 `hc --skill`을 따른다. 권한 승인 창에서 멈춘 agent는 사용자가 답한다. 조정자는 `hc read`로 본 승인 내용을 사용자에게 보이고, `hc attach <주소>`로 붙어 답해 달라고 한다.
- **wait로 오는 것.** agent가 보고 없이 turn을 끝낸 것은 wait만 알려 준다. 그래서 Bash tool의 `run_in_background`로 `hc wait --children any --json --timeout 1800`을 띄워 둔다. wait는 agent의 turn이 끝나거나 조정자에게 메시지가 오거나 시간이 다 되면 돌아온다.

wait가 돌아올 때마다 다음을 한다.

1. § 상태 한 장을 실행한다. hc 상태는 `idle`이나 `done`인데 상태 파일은 "진행: 진행 중"인 agent는 보고 없이 멈춘 agent다. `hc read <이름> --lines 50`으로 지금 화면을 보고 판단한다.
2. 할 일이 있으면 하고, board의 해당 문제 현황을 고친다.
3. agent가 남아 있으면 wait를 다시 띄운다.

입력으로 온 알림을 받아 행동했을 때도 board의 해당 문제 현황을 고친다.

## 상태 한 장

공통 § 상태 한 장을 `hc`로 실행한다. 조정자가 띄운 agent만 hc 상태가 보인다.

```bash
python3 ~/.claude/skills/herdr-fleet-common/fleet_status.py hc <fleet 디렉터리>
```

시각이 오래된 agent는 `hc read <이름> --lines 50`으로 지금 화면을 본다.

## 정기 보고

30분마다 공통 § 정기 보고를 한다. 때를 알리는 타이머는 Bash tool의 `run_in_background`로 띄운 `sleep 1800`이다. 끝났다는 알림이 오면 보고한 다음 다시 띄운다. 타이머는 보고할 때만 알리고, agent의 소식은 § 알림 받기의 wait가 받는다.

## 닫기

결과를 받은 agent는 바로 `hc kill <이름>`과 `hc rm <이름>`으로 닫고, 공통 § 닫기대로 상태 파일을 옮긴다. agent를 모두 닫았으면 § 알림 받기의 wait와 정기 보고의 타이머도 멈추고, 공통 § 끝내기대로 마지막 보고를 한다.
