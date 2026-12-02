# 0168 — 2026-12-03 upstream clone이 실패하면 다시 시도함

ADR 0165 후속의 첫 문제를 고쳤다. GitHub clone은 가끔 `fatal: expected 'packfile'`처럼 한 번만 실패하고, 다시 실행하면 성공한다. 그런데 `bin/check-updates --deep`은 clone을 한 번만 시도해서, 그 source에서 온 item이 모두 error로 끝났다. 새 모듈 `lib/gitclone.py`의 `clone()`은 실패하면 반쯤 만든 디렉터리를 지우고 2초, 다음에는 5초를 기다렸다가 다시 시도해서 최대 3번 실행한다. timeout은 호출한 쪽이 기다릴 시간을 이미 정한 것이므로 다시 시도하지 않는다.

같은 방식의 clone을 하는 세 곳이 모두 이 helper를 쓴다. `lib/updates.py`의 `--deep` clone, `lib/adoption.py`의 `Upstream`(`bin/adopt`와 `bin/re-pin`), `lib/targets.py`의 marketplace pin 조회다. marketplace 조회는 helper가 실패한 clone 디렉터리를 지우므로 임시 디렉터리 안의 하위 디렉터리에 clone한다.

## Considered Options

- `--deep`의 clone에만 넣기: 변경은 가장 작지만, `bin/re-pin` 도중 같은 오류가 나면 그 source의 item을 손으로 다시 옮겨야 한다.
- 일시적인 오류의 stderr 문구만 골라 다시 시도하기: git과 GitHub의 오류 문구를 목록으로 관리해야 한다. 없는 repo처럼 다시 해도 소용없는 실패는 7초를 더 기다리는 것으로 끝난다.

`git ls-remote`(fast check의 HEAD 조회)는 이번 범위가 아니다. 실패하면 그 source가 unreachable로 보고되고, 실행 전체를 다시 돌리면 된다.
