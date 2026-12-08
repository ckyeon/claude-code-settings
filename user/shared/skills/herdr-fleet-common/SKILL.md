---
name: herdr-fleet-common
description: herdr fleet 공통 규칙. board, 상태 파일, 지시서, 내보낼 산출물, 초안 자리, 상태 한 장, 정기 보고, 닫기, 끝내기를 담는다. `herdr-fleet`과 `herdr-core-fleet` skill이 시작할 때 읽는다.
---

# herdr fleet 공통 규칙

fleet은 한 세션이 띄워 함께 운영하는 agent 묶음이고, fleet을 띄운 세션이 조정자다. 이 skill은 herdr TUI용 `herdr-fleet` skill과 Herdr desktop app용 `herdr-core-fleet` skill이 함께 쓰는 규칙을 담는다. 규칙을 실행하는 명령은 두 skill에 있다.

## fleet 디렉터리

조정자 scratchpad 아래에 `fleet/`을 만들고, 그 안에 `status/`, `drafts/`, `done/`을 만든다. 아래에서 `F`는 `fleet/`의 절대 경로다.

## board

board(`$F/board.md`)는 과제의 성공 기준에서 뽑은 풀어야 할 문제 목록이고, 문제마다 맡은 agent와 현황을 한 줄로 적는다. board는 조정자만 고친다. 알림을 받아 행동했으면 board의 해당 문제 현황도 고친다.

## 내보낼 산출물

내보낼 산출물은 fleet 밖으로 나가는 결과물이다. 사용자에게 건네는 문서, 서버가 서비스하는 파일, main branch가 그 예다.

- 둘 이상의 agent 결과가 같은 내보낼 산출물로 모이면 검수 agent를 하나 둔다. 결과를 내는 agent는 자기 초안 자리에만 쓰고, 검수 agent는 조정자가 넘겨주는 초안을 검수한다.
- 결과를 내는 agent가 하나뿐이면 조정자가 검수한다.
- 내보낼 산출물이 사용자 밖의 사람에게 바로 닿으면(고객이 쓰는 서버, 공개되는 문서 등) 과제에 적혀 있어도 내보낼 때마다 사용자 승인을 받는다. 조정자가 검수를 마친 내용이나 diff를 사용자에게 보이고, 승인을 받은 다음 내보낸다. 검수 agent는 내보낼 준비가 되면 그 내용을 요청 줄에 올리고 승인을 기다린다. 사용자의 repo 안에서 끝나는 내보내기는 과제가 정한 대로 한다.

## 초안 자리

파일 초안의 자리는 `$F/drafts/<이름>/`이다. 코드 초안의 자리는 그 agent의 branch다. agent 여럿이 동시에 코드를 쓰면 agent마다 worktree가 있어야 한 agent의 checkout이 다른 agent의 작업 파일을 바꾸지 않는다. 그래서 사용자에게 agent마다 worktree를 만들지 묻는다.

- 사용자가 원하면 agent마다 worktree를 만들고 그 안에서 agent를 띄운다.
- 원하지 않으면 한 checkout의 작업 branch 하나에서 agent마다 고칠 파일을 겹치지 않게 나누고, 조정자가 agent마다 따로 commit한다.

## 상태 파일

상태 파일은 agent마다 하나이고 경로는 `$F/status/<이름>.md`다. 파일 이름은 그 agent의 herdr 이름이나 hc 이름과 같게 한다. 맨 위 네 줄의 형식이다. 다섯째 줄부터는 자유롭게 쓴다.

```
진행: 진행 중 | 대기 | 끝남
맡은 일: <한 줄>
막힌 것: 없음 | <한 줄>
요청: 없음 | <조정자에게 바라는 것 한 줄, 예: reset>
```

다른 agent의 결과나 사용자 승인을 기다리는 동안은 "진행: 대기"로 쓴다. 그래야 조정자가 기다리는 agent와 보고 없이 멈춘 agent를 구별한다. 무엇을 기다리는지는 "막힌 것:" 줄에 적는다. 조정자는 이 줄을 보고 기다리는 agent에게 결과를 넘긴다.

## 지시서

지시서마다 agent 이름, 결과를 쓸 곳, 상태 파일의 절대 경로, § 상태 파일의 형식과 그 설명을 적는다. 그리고 "상태가 바뀔 때마다 맨 위 네 줄을 고친다"고 적는다. 보고하는 방법은 두 skill이 각자 더한다.

지시서를 보내기 전에 조정자가 그 agent의 상태 파일을 § 상태 파일의 형식으로 만들어 둔다. 진행은 진행 중, 막힌 것과 요청은 없음으로 쓴다. 그래야 agent가 상태 파일을 처음 고치기 전에 멈춰도 조정자가 알아챈다.

## 상태 한 장

진척은 상태 한 장으로 본다. 상태 한 장은 agent마다 herdr나 hc가 보는 상태, 상태 파일을 마지막으로 고친 시각, 맨 위 네 줄을 보여 준다. 이 skill 폴더의 `fleet_status.py`가 만든다. 첫 인자는 herdr TUI에서 `herdr`, Herdr desktop app에서 `hc`다.

```bash
python3 ~/.claude/skills/herdr-fleet-common/fleet_status.py <herdr|hc> <fleet 디렉터리>
```

시각이 오래된 agent는 상태 파일 대신 지금 화면을 보고 판단한다.

## 정기 보고

fleet이 도는 동안 30분마다 board를 고친 다음 그 내용으로 사용자에게 한 장으로 보고한다.

- 풀고 있는 문제별 현황
- 목표에 수치가 있으면 목표 대비 수치
- 놓치고 있을지 모르는 것 하나

## 닫기

결과를 받은 agent는 바로 닫는다. 닫기 전에 상태 한 장의 "막힌 것:" 줄에서 이 agent의 결과를 기다리는 agent를 찾고, 있으면 결과가 있는 곳을 그 agent에게 보낸다. 닫은 agent의 상태 파일은 `$F/done/`으로 옮긴다.

## 끝내기

fleet은 board의 문제가 모두 풀렸거나 사용자가 멈추라고 하면 끝난다. 사용자가 멈추라고 했을 때 남은 agent가 있으면, 닫을지 사용자에게 물은 다음 § 닫기대로 닫는다. agent를 모두 닫았으면 board로 사용자에게 마지막 보고를 한다. 알림 장치를 멈추는 단계는 두 skill의 § 닫기에 있다.
