# 0191 — 이 repo에도 STATUS.md를 두고, 그 파일만 고치는 commit은 ADR을 쓰지 않는다

ADR 0176의 규칙을 이 repo에도 적용해 root에 `STATUS.md`를 둔다. 남은 일이 ADR의 후속 절, auto memory, `.eval-work/`의 메모에 흩어져 있어서 다음에 할 일을 한곳에서 볼 수 없었다. 초안을 만들 때도 ADR 0172가 남겼다고 적은 finding 두 개를 할 일로 옮겼다가, ADR 0174에서 이미 처리한 것을 확인하고 뺐다.

- **ADR 예외.** 이 repo는 모든 변경에 ADR을 쓰지만, `STATUS.md`만 고치는 commit은 예외로 한다. 이 파일은 할 일 하나가 끝날 때마다 바뀌고, 결정이 아니라 상태를 담는다. 작업 commit 바로 다음에 그 hash를 적어 따로 commit한다.
- **memory 정리.** 규칙대로 `project` memory를 나눴다. `implicit-state-machines` skill 초안의 상태와 `open-code-review` 도입 보류는 `STATUS.md`로 옮겼다. `/teach`를 repo 밖에서 돌린다는 것은 작업 지시라서 `CLAUDE.md`로 옮겼다.

## open-code-review를 보류한 이유

2026-11-24에 alibaba/open-code-review를 검토하고 들이지 않았다. 이 기록은 memory에만 있었으므로 여기 남긴다.

- 별도 API key 과금이 없는 delegation 모드만 쓸 수 있다. 이 모드가 더하는 것은 파일 선정, rule 매칭, coverage 보고이고, 큰 diff에서 효과가 난다.
- 비용은 전역 npm CLI 설치, 그 CLI를 선언하는 방식 결정, 잦은 release에 맞춘 re-pin이다.
- `code-review` skill이 파일 수십 개짜리 diff에서 파일을 건너뛰거나 줄 위치를 틀리면 다시 검토한다. 먼저 같은 diff에 `ocr delegate preview`와 `code-review`를 돌려 비교한다.
- 들인다면 `skills/open-code-review-delegate`를 copied로 들인다. 검토할 때 본 공식 Claude Code plugin은 command가 묻지 않고 코드를 고치므로 쓰지 않는다.
