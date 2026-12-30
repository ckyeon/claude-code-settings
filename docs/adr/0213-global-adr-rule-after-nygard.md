# 0213 — 2026-12-31 모든 프로젝트에 Nygard 방식의 ADR 규칙을 둔다

ADR을 언제, 어떤 형식으로 쓰는지 정한 `user/shared/rules/adr.md`를 더한다. 지금까지 ADR 작성 방법은 `domain-modeling` skill에만 있어서, 이 skill이 불리지 않은 세션에서는 결정이 기록되지 않았다. 기준과 형식은 Michael Nygard의 [Documenting Architecture Decisions](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions)를 따른다.

## 결정

- 구조, 비기능 특성, 의존성, 인터페이스, 구축 기법에 영향을 주고 프로젝트의 나머지 진행에도 영향을 주는 결정을 적는다. 세 조건을 모두 요구하는 `domain-modeling`의 기준보다 넓다.
- 절은 Nygard의 이름과 순서대로 Context, Decision, Status, Consequences로 쓴다.
- Claude가 고른 결정은 먼저 "Proposed"로 적고 사용자에게 알린다. 사용자가 동의하면 "Accepted"로 바꾼다.
- 바뀐 결정의 ADR은 지우지 않고 "Superseded by ADR NNNN"으로 표시한다. ADR 0166은 다른 프로젝트가 upstream 방식대로 옛 ADR을 지우게 두었는데, 그 부분을 바꾼다.
- 새 결정 문서의 기본값을 `docs/decisions.md`에서 `docs/adr/`로 바꾼다. ADR 0177의 해당 항목을 바꾼다. 이미 `docs/decisions.md`를 쓰는 프로젝트는 그대로 둔다.
- `cloud/install.sh`가 이 규칙도 복사한다. `status-file.md`가 이 규칙을 가리키므로 cloud 세션에도 함께 있어야 한다.
- 이 repo는 변경마다 ADR을 쓰는 지금 방식을 유지하고, `CLAUDE.md`에 그렇게 적는다.

## 원문과 다르게 둔 것

- 경로는 `doc/arch/adr-NNN.md` 대신 이미 쓰고 있는 `docs/adr/NNNN-slug.md`로 한다.
- 원문은 옛 ADR을 "deprecated" 또는 "superseded"로 표시할 수 있다고 하고 둘을 구분하지 않는다. 한 가지로 통일하려고 "Superseded"만 쓴다.
- "한두 쪽"에 3,000자라는 상한을 더했다. markdown 파일에는 쪽이 없기 때문이다. 3,000자는 한국어 두 쪽을 어림한 값이다.
- 고르지 않은 대안의 이유를 Decision에 적게 했다. 원문에는 대안을 적을 곳이 없다.

## 확인

원문과 규칙만 받은 새 agent가 문장 단위로 대조해 7건을 짚었고, 그중 6건을 반영했다. 규칙이 원문과 실제로 어긋난 것은 3건이었다.

- 반영할 변경이 있는 결정만 적는 것처럼 읽혀, 원문이 특히 유용하다고 한 장기 계획이 빠졌다.
- "has an effect on"을 "좌우하는"으로 옮겨 기준이 원문보다 높아졌다.
- 새 ADR이 아직 "Proposed"인데 옛 ADR을 바로 "Superseded"로 바꾸게 되어 있었다.

고친 규칙으로 임시 repo 네 개에서 세션을 한 번씩 돌렸다.

| 요청 | 결과 |
|---|---|
| 사용자가 정한 저장 방식 변경 | "Accepted" ADR을 썼다 |
| 같은 변경, 이전 결정을 담은 ADR이 있음 | 새 ADR을 쓰고 옛 ADR에는 Status 절만 더해 "Superseded by ADR 0002"로 표시했다 |
| Claude에게 맡긴 재시도 정책 | "Proposed" ADR을 쓰고 동의하는지 물었다 |
| 도움말 오타 수정 | ADR을 쓰지 않았다 |

## Considered Options

- **`_base` template에만 넣기**: 이미 있는 프로젝트에는 닿지 않는다.
- **`domain-modeling` skill을 고치기**: 들여온 skill이라 re-pin할 때마다 손으로 합쳐야 한다. 규칙에서 skill보다 우선한다고 적는 쪽을 택했다.
- **hook으로 강제하기**: 결정이 있었는지를 script로 판정하기 어렵다.

## Consequences

- 모든 세션의 context에 약 1,700자가 더해진다.
- 기준이 넓어져 ADR이 늘어난다. 너무 많다고 느끼면 기준부터 다시 본다.
- 규칙은 지시문이라 Claude가 빠뜨릴 수 있다.
- 사용자가 "Proposed" 결정에 동의하지 않을 때 그 ADR을 어떻게 할지는 원문에 없어 규칙에도 적지 않았다.
- 이미 있는 ADR의 형식은 고치지 않으므로, 한 프로젝트 안에 두 형식이 섞일 수 있다.
