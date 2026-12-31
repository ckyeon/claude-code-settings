# 0221 — 2026-12-31 skill-creator는 claude.ai에서 동기화되는 사본만 쓴다

plugin `skill-creator`의 선언을 지우고 이 기기에서도 제거한다. claude.ai에서 동기화되는 `anthropic-skills:skill-creator`가 같은 description으로 함께 떠 있었고, 두 사본의 본문과 script가 서로 달랐다.

- 이 기기의 기록에서 skill 목록에 skill-creator가 있던 세션 535개는 모두 두 사본을 함께 받았다. 둘 중 어느 쪽을 쓸지 정한 규칙은 없었다.
- `claude-ai/skills/korean-review/evals/`는 case마다 폴더를 두고 그 안에 `prompt.md`와 `graders/`를 넣는다. 이 형식을 설명하는 문서는 동기화되는 사본에만 있다.
- `board-titles` case를 skill이 있을 때와 없을 때 한 번씩 돌리고 두 사본의 script로 집계했다. 동기화되는 사본은 두 실행의 점수를 냈다. plugin 사본은 "No eval directories found"라고 출력하고 0%로 집계했다.

## Considered Options

- **plugin 사본만 남긴다.** `korean-review`의 eval case를 옛 형식으로 다시 써야 하고, `claude plugin eval`로는 돌릴 수 없게 된다.

## Consequences

- 동기화되는 skill은 이 repo가 관리하지 않으므로 내용이 언제 바뀌는지 알 수 없다. `docs/scope.md`가 이런 항목을 범위 밖으로 둔다.
- claude.ai 동기화를 끈 기기에는 이 skill이 없다. 그런 기기에서 필요하면 `/plugin install skill-creator@claude-plugins-official`로 설치한다.
