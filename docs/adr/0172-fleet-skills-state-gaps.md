# 0172 — 2026-12-08 fleet skill이 알리지 못하던 agent를 알리고, 대기에서 나가는 길과 fleet의 끝을 적음

`docs/research/implicit-state-machines-prompt.md`의 일반화된 프롬프트를 직접 쓴 user-scope 설정에 처음 돌려 보았다(ADR 0171). 읽기만 하는 1단계에서 finding 7개가 나왔고, 사용자는 그중 herdr fleet skill 세 개에 걸친 F1, F2, F5를 고치기로 했다. 근거로 든 줄은 이 세션에서 직접 확인했다. 보고서는 세션 scratchpad에 있어 지워지므로 세 finding을 여기 적는다.

- **F1. 알림이 닿지 않는 agent가 있었다.** digest와 `fleet_status.py`는 상태 파일이 있는 agent만 돈다. agent가 상태 파일을 처음 쓰기 전에 질문을 남기고 멈추면 아무 알림이 없었다. digest는 herdr 목록에서 이름이 사라진 agent도 알리지 못했다. `/herdr` skill은 "A name ... is cleared when that agent exits"라고 적는다. 또 `herdr agent list`가 실패하면 herdr 상태를 쓰는 검사가 모두 조용히 꺼졌다.
- **F2. `진행: 대기`에서 나가는 transition이 없었다.** 무엇을 기다리는지 적는 자리가 없었고, 조정자가 agent를 닫을 때 그 결과를 기다리는 agent를 찾는 단계도 없었다. 검수 agent는 "들어오는 초안을 지켜보며" 검수한다고 했지만, turn을 끝낸 agent는 다음 입력이 올 때까지 아무것도 지켜보지 못한다.
- **F5. fleet의 끝이 정해져 있지 않았다.** `herdr-fleet`은 agent를 모두 닫은 뒤에도 digest가 만료될 때마다 조건 없이 다시 띄웠다. `herdr-core-fleet`은 모두 닫으면 wait와 타이머를 멈추므로 같은 결정을 두 skill이 다르게 적고 있었다. 사용자가 멈추라고 할 때의 처리는 두 skill 모두에 없었다.

## 결정

- 조정자는 지시서를 보내기 전에 agent마다 상태 파일을 만들어 둔다. 진행은 진행 중, 막힌 것과 요청은 없음이다. 상태 파일을 쓰기 전에 멈춘 agent도 기존의 "보고 없이 멈춤" 검사에 걸린다. 두 fleet skill의 지시서 단계가 공통 § 지시서를 따르므로 공통 skill에만 적었다.
- digest는 상태 파일이 끝남이 아닌데 herdr 목록에 이름이 없는 agent를 "herdr 목록에 없음"으로 알린다. `herdr agent list`를 읽지 못하면 "herdr agent list 실패"를 한 줄 내고 herdr 상태를 쓰는 검사를 건너뛴다. `fleet_status.py`는 이미 "목록에 없음"을 보여 주므로 고치지 않았다.
- 대기할 때는 무엇을 기다리는지 "막힌 것:" 줄에 적는다. 조정자는 agent를 닫기 전에 그 agent의 결과를 기다리는 agent를 찾아 결과가 있는 곳을 보낸다. 검수 agent는 조정자가 넘겨주는 초안을 검수한다. 이 결정은 사용자가 "검수 agent를 누가 깨우는지 모르겠다"고 답해서 조정자가 넘기는 쪽으로 정했다. 조정자는 결과를 내는 agent의 끝남 알림을 받는 쪽이다.
- 공통 skill에 § 끝내기를 두었다. fleet은 board의 문제가 모두 풀렸거나 사용자가 멈추라고 하면 끝난다. 사용자가 멈추라고 했는데 agent가 남았으면 닫을지 묻는다. 모두 닫으면 마지막 보고를 한다. 두 fleet skill의 § 닫기는 알림 장치를 멈춘 다음 § 끝내기대로 마지막 보고를 하게 했고, `herdr-fleet`은 닫지 않은 agent가 남아 있을 때만 digest를 다시 띄운다.

## 검증

digest snippet을 고치기 전과 후로 나눠, 가짜 상태 파일 7개와 가짜 `herdr agent list` 출력으로 돌렸다.

| 입력 | 고치기 전 | 고친 뒤 |
|---|---|---|
| 진행 중인데 목록에 없음 | 알림 없음 | herdr 목록에 없음 |
| 대기인데 목록에 없음 | 알림 없음 | herdr 목록에 없음 |
| 끝남이고 목록에 없음 | 진행: 끝남 | 같음 |
| 대기이고 `idle`인 검수 agent | 막힌 것 줄만 | 같음. ADR 0120에서 없앤 오탐이 돌아오지 않았다 |
| 진행 중이고 `idle`, `blocked` | 멈춤, blocked | 같음 |
| 목록을 읽지 못함 | herdr 검사가 조용히 꺼짐 | herdr agent list 실패 |

문서 변경은 실제 fleet으로 재지 않았다.

## Consequences

- digest의 Python은 ADR 0120의 eval을 거친 그대로였는데 이번에 바뀌었다. 이 변화는 eval로 다시 재지 않았다.
- 대기에 들어가며 "막힌 것:" 줄을 쓰면 digest와 `herdr-core-fleet`의 보고 규칙이 그때 한 번 알린다. 기다리는 동안 거듭 알리지는 않는다.
- agent가 늦게 떠서 digest가 처음 돌 때 아직 `idle`이면, 미리 만든 상태 파일 때문에 "보고 없이 멈춤"이 한 번 잘못 나올 수 있다. 두 fleet skill은 지시서를 모두 보낸 다음에 알림 장치를 띄운다.
- 고치지 않고 남긴 finding이 있다. F3과 F6은 문장 하나씩이고 사용자 결정을 기다린다. F4는 inbox에 이미 있는 건의와 같은 버그라서 건의 처리 절차로 다룬다. F7은 드문 조건이라 보류했다. `herdr-core-fleet`이 권한 모드를 물은 다음 `hc templates`를 보는 순서도 남겼다. 이 기기에는 template이 없어서 지금은 일어나지 않는다.
