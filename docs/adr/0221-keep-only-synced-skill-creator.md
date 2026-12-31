# 0221 — 2026-12-31 skill-creator는 claude.ai에서 동기화되는 사본만 쓴다

plugin `skill-creator`의 선언을 지우고 이 기기에서도 제거한다. claude.ai에서 동기화되는 `anthropic-skills:skill-creator`가 같은 description으로 함께 떠 있었고, 두 사본의 본문과 script가 서로 달랐다.

- 이 기기의 기록에서 skill 목록에 skill-creator가 있던 세션 535개는 모두 두 사본을 함께 받았다. 둘 중 어느 쪽을 쓸지 정한 규칙은 없었다.
- `claude-ai/skills/korean-review/evals/`는 case마다 폴더를 두고 그 안에 `prompt.md`와 `graders/`를 넣는다. 이 형식을 설명하는 문서는 동기화되는 사본에만 있다.
- `board-titles` case를 skill이 있을 때와 없을 때 한 번씩 돌리고 두 사본의 script로 집계했다. 결과 파일을 두는 폴더 배치가 서로 달라서, 동기화되는 사본의 배치로 놓은 결과를 plugin 사본의 script는 찾지 못했다. plugin 사본의 배치로 옮기면 같은 점수가 나온다. 두 사본을 섞어 쓰면 집계가 비게 된다.

## Considered Options

- **plugin 사본만 남긴다.** `korean-review`의 eval case를 옛 형식으로 다시 써야 하고, `claude plugin eval`로는 돌릴 수 없게 된다.

## Consequences

- 동기화되는 skill은 이 repo가 관리하지 않으므로 내용이 언제 바뀌는지 알 수 없다. `docs/scope.md`가 이런 항목을 범위 밖으로 둔다.
- claude.ai 동기화를 끈 기기에는 이 skill이 없다. 그런 기기에서 필요하면 쓰는 프로젝트에서 `claude plugin install skill-creator@claude-plugins-official --scope local`로 설치한다. 기본값인 user scope로 설치하면 모든 기기가 함께 쓰는 `user/shared/settings.json`에 적힌다.
