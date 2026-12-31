# 0226 — 2026-12-31 `craft-goal` skill과 그 eval case를 지운다

`/goal`에 넣을 조건을 대신 써 주던 `craft-goal`과, 이 skill이 불리는지만 재던 eval case `skill-trigger-craft-goal`을 지운다. 이 skill은 2026-09-01 이후 11번 불렸는데 그중 10번은 eval이 불렀고, 남아 있는 입력 기록에서 `/craft-goal`과 `/goal`은 2026년 5월이 마지막이다. 사용자가 지우기로 했다.

- 나머지 한 번을 누가 불렀는지는 기록이 남아 있지 않다. 2026-09-01부터 이 결정 전까지 사용자가 직접 입력한 글에는 goal이라는 낱말이 없었다.
- description이 622자로 이 repo의 skill 가운데 가장 길었다. 모든 세션의 skill 목록에서 그만큼 자리가 빈다.
- 조건을 쓰는 방법은 [공식 문서](https://code.claude.com/docs/en/goal)의 "Write an effective condition"에 있다. 끝난 상태, 확인 방법, 바뀌면 안 되는 것, turn 한도를 적으라고 하며, 이 skill이 넣던 항목과 거의 같다. 2026-12-31에 확인했다.
- `bin/check-integrity`가 skill로 보지 않는 이름 목록에서 `auto-approve`를 뺀다. 이 skill의 본문에만 나오던 이름이고, Claude Code에 그런 명령은 없다. 이제 `goal`과 `plan`이 나오는 skill도 없지만, 둘은 실제로 있는 명령이라 남긴다.

ADR 0090이 정한 skill trigger case는 8개에서 7개가 된다.

## Considered Options

- **skill을 남기고 목록에서만 빼기**: `disable-model-invocation: true`를 넣으면 description이 context에 들어가지 않는다. 사용자가 직접 부르는 일도 없으므로 남겨 둘 이유가 없다.

## Consequences

- 조건을 써 달라고 하면 Claude가 skill 없이 쓴다. 조건을 대신 써 주는 명령은 Claude Code에 없다.
- eval case는 24개에서 23개가 된다. `evals/history/`의 기준선 두 개에는 지운 case의 절이 그대로 남는다.
- 다시 필요하면 이 repo의 commit `264ad77`에 있는 `user/shared/skills/craft-goal`을 가져온다.
