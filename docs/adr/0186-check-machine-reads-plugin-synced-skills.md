# 0186 — check-machine이 plugin으로 동기화된 claude.ai skill을 비교한다

ADR 0127은 claude.ai에 올린 skill이 `~/.claude/skills/synced/<계정>/<이름>/`으로 동기화된다고 보고 `bin/check-machine`이 그 사본을 원본과 비교하게 했다. 2026-12-18에 `korean-review`를 다시 올리고 확인해 보니, 지금 Claude Code는 올린 skill을 plugin으로 바꿔 `~/.claude/plugins/synced/<계정>/<이름>/skills/<이름>/`에 둔다. 폴더 날짜로 보면 2026-12-12쯤부터다. meta 파일에는 marketplace "My Uploads"로 적혀 있다. `check-machine`은 이 위치를 보지 않아서, skill이 동기화되어 있어도 "has not synced" 오류를 냈다.

그래서 `check-machine`은 plugin 위치를 먼저 보고, 거기에 사본이 없을 때만 예전 위치를 본다. 예전 위치를 남긴 이유는 다른 기기의 Claude Code 버전이 다르면 아직 예전 구조로 동기화될 수 있어서다.

## 세대 중에서 고르는 사본

올릴 때마다 `<이름>~g2`, `<이름>~g3`처럼 세대 폴더가 하나씩 늘고, 예전 세대는 남는다. 2026-12-18에는 `korean-review`, `korean-review~g2`, `korean-review~g3`가 함께 있었다. 그중 `~g2`에만 `.in_use` 폴더가 있었고, 그 안의 이름은 그때 실행 중이던 Claude Code 세션 다섯 개의 PID였다. 실행 중인 세션은 시작할 때의 세대를 계속 쓰므로, 예전 세대가 원본과 다른 것은 문제가 아니다. 그래서 계정마다 번호가 가장 큰 세대만 비교한다. 번호가 없는 폴더는 1세대로 본다. 번호는 문자가 아니라 숫자로 비교한다.

## 동기화되는 때

올리는 것만으로는 동기화되지 않았다. 올린 뒤 기존 세션들에서는 아무것도 바뀌지 않았고, headless 세션을 하나 띄우자 그 시각에 `~g3`가 생겼다. 그 전의 동기화도 세션이 시작된 지 1초 뒤에 끝났다. 그래서 오류 문구와 `claude-ai/README.md`에 "올린 다음 Claude Code 세션을 시작한다"를 적었다.

## Consequences

- `tests/run.sh`에 두 검사를 더했다. 하나는 번호가 가장 큰 세대를 비교하는지, 다른 하나는 번호를 숫자로 비교하고 이름이 다른 plugin을 세대로 보지 않는지다.
- 세대 번호의 뜻과 `.in_use`의 쓰임은 문서가 아니라 관찰한 사실에 기댄다. Claude Code가 이 구조를 바꾸면 이 검사도 다시 고쳐야 한다.
