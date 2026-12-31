# 0227 — 2026-12-31 eval의 `off-all` 조건을 지운다

`evals/run.py`와 `evals/README.md`에서 조건 `off-all`을 뺀다. `--safe-mode`로 모든 customization을 끄는 조건인데, 2026-10-15에 eval과 함께 넣은 뒤로 이 조건을 쓴 case가 없고 저장된 결과와 `evals/history/`에도 나오지 않는다. ADR 0087이 정한 끄는 방법 세 가지 가운데 `off-memory`와 `off-skills`만 남는다.

judge는 전처럼 `--safe-mode`로 돈다. 사용자의 설정이 채점에 섞이지 않게 하려는 것이라 이 조건과 상관이 없다.

## Consequences

- 모든 설정을 끈 상태와 비교할 일이 생기면 `evals/run.py`의 `ARMS`에 `"off-all": ({}, ["--safe-mode"])` 한 줄을 다시 넣는다.
