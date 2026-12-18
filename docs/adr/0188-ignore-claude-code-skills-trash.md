# 0188 — Claude Code가 쓰는 skills/.trash를 git에서 뺀다

`~/.claude/skills`는 `user/shared/skills`를 가리키는 symlink라서, Claude Code가 `~/.claude/skills/.trash`로 옮긴 skill이 repo 안에 생긴다. 2026-12-18에는 실행 중인 Claude Code 세션이 예전 동기화 위치의 `korean-review`, `english-vocab`, `grilling`, `handoff`를 이 폴더로 옮겼다. claude.ai skill이 plugin으로 동기화되기 시작한 뒤의 일이다(ADR 0186). Claude Code가 쓰는 상태는 범위 밖이므로, `user/shared/skills/synced/`와 같은 이유로 `.gitignore`에 더했다. 이 폴더가 commit되지 않은 변경으로 잡혀 `bin/check-machine`이 늘 경고를 내던 것도 없어진다. 폴더 안의 파일은 Claude Code의 것이라 지우지 않는다.
