# 0217 — 2026-12-31 `teach` skill을 지운다

`teach`는 2026-11-04 뒤로 쓰지 않았고, 사용자가 지우기로 했다. `/teach`를 이 repo 밖에서 돌리라는 `CLAUDE.md`의 guardrail도 함께 지운다.

ADR 0042는 `ask-matt`가 안내하는 skill이 빠지면 integrity 오류가 남는다는 이유로 `teach`까지 한꺼번에 들였다. 실제로는 오류가 아니라 warning 1개만 남는다. `ask-matt`는 upstream 그대로 두는 사본이라 고치지 않는다. 그대로 두면 `bin/check-integrity`가 계속 warning을 내서 새 warning이 묻히므로, 이 검사가 skill로 보지 않는 이름 목록에 `teach`를 넣는다.

## Consequences

- `/ask-matt`가 `/teach`를 안내할 수 있지만 그 skill은 없다.
- 이 skill로 학습 폴더를 만들어 둔 repo에는 다음 lesson을 정하는 절차와 기록 형식이 남지 않는다.
- 다른 skill이 "`/teach` skill"처럼 일을 넘기면 전처럼 오류가 난다. 이름 목록은 warning을 내는 느슨한 검사에만 쓰인다.
- 다시 필요하면 mattpocock/skills의 `688f28b1`에 있는 `skills/productivity/teach`에서 가져온다.
