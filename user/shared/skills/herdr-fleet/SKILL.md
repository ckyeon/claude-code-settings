---
name: herdr-fleet
description: herdr fleet, 곧 한 세션이 herdr agent 여럿을 함께 운영하는 절차. herdr TUI 안(`HERDR_ENV=1`)에서 herdr agent를 셋 넘게 띄울 때 쓴다.
---

# herdr fleet

agent 하나를 띄우고 다루는 명령은 `/herdr` skill을 따른다. fleet의 공통 규칙은 `herdr-fleet-common` skill에 있고, 이 skill은 그 규칙을 herdr TUI에서 실행하는 단계를 담는다. 시작하기 전에 Skill tool로 `herdr-fleet-common`을 불러 읽는다. 아래의 "공통 §"은 그 skill의 절이다.

## 시작할 때

1. 공통 § fleet 디렉터리대로 `fleet/`을 만든다.
2. 공통 § board대로 board를 만든다.
3. 공통 § 내보낼 산출물대로 내보낼 산출물을 정한다. 둘 이상의 agent 결과가 한 산출물로 모이면 검수 agent도 띄울 agent 목록에 넣는다.
4. 공통 § 초안 자리대로 초안 자리를 정한다. `/herdr` skill은 사용자가 요청할 때만 worktree를 만들므로, worktree는 사용자에게 물은 다음에 만든다. 사용자가 원하면 agent마다 `herdr worktree create --branch <그 agent의 branch>`로 worktree를 만들고 그 안에서 agent를 띄운다.
5. 지시서마다 공통 § 지시서의 항목을 적고, "보고와 요청은 상태 파일에만 쓴다"고 적는다.
6. § digest를 Monitor로 띄운다.

모든 agent에게 지시서를 보냈고 digest가 떠 있으면 시작이 끝난다.

## 상태 한 장

공통 § 상태 한 장을 `herdr`로 실행한다.

```bash
python3 ~/.claude/skills/herdr-fleet-common/fleet_status.py herdr <fleet 디렉터리>
```

시각이 오래된 agent는 `herdr agent read <이름>`으로 지금 화면을 본다.

## digest

digest는 조정자가 행동할 변화만 한 줄로 알리는 Monitor다. 다음 중 하나가 바뀔 때만 한 줄을 낸다.

- 상태 파일의 요청이나 막힘, 또는 "진행: 끝남"
- herdr 상태가 `blocked`인 agent
- herdr 상태는 `idle`이나 `done`인데 상태 파일은 "진행: 진행 중"인 agent. 보고 없이 멈춘 agent다.
- 상태 파일은 "진행: 끝남"이 아닌데 herdr 목록에 이름이 없는 agent. 보고 없이 끝난 agent다. herdr는 agent가 끝나면 그 이름을 목록에서 지운다.
- `herdr agent list`를 읽지 못함. 이때는 herdr 상태를 쓰는 위의 세 검사를 건너뛴다.

```bash
F=<fleet 디렉터리>
prev=""
while true; do
  cur=$(herdr agent list 2>/dev/null | python3 -c '
import json, os, sys
d = os.path.join(sys.argv[1], "status")
try:
    st = {a["name"]: a["agent_status"] for a in json.load(sys.stdin)["result"]["agents"] if "name" in a}
except Exception:
    st = None
out = [] if st is not None else ["herdr agent list 실패"]
for f in sorted(os.listdir(d)):
    n = f[:-3]
    head = open(os.path.join(d, f)).read().splitlines()[:4]
    out += [n + " " + l for l in head if l == "진행: 끝남" or (l.startswith(("막힌 것:", "요청:")) and not l.endswith(": 없음"))]
    if st is None:
        continue
    if st.get(n) == "blocked":
        out.append(n + " herdr blocked")
    elif st.get(n) in ("idle", "done") and "진행: 진행 중" in head:
        out.append(n + " 보고 없이 멈춤")
    elif n not in st and "진행: 끝남" not in head:
        out.append(n + " herdr 목록에 없음")
print("; ".join(out))
' "$F")
  [ "$cur" != "$prev" ] && echo "fleet: ${cur:-요청, 막힘, 끝남, 멈춤 없음}"
  prev=$cur
  sleep 60
done
```

`timeout_ms`는 최대값인 1800000으로 둔다. 만료 알림이 오면 § 정기 보고를 하고, 닫지 않은 agent가 남아 있으면 다시 띄운다.

알림을 받아 행동했으면 board의 해당 문제 현황도 고친다.

## 정기 보고

digest가 만료될 때마다, 곧 30분마다 공통 § 정기 보고를 한다.

## 닫기

결과를 받은 agent는 바로 `herdr pane close <pane_id>`로 닫고, 공통 § 닫기대로 상태 파일을 옮긴다. agent를 모두 닫았으면 digest를 멈추고, 공통 § 끝내기대로 마지막 보고를 한다.
