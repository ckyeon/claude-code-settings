# 0215 — 2026-12-31 STATUS.md를 작업 commit에 함께 넣고, commit hash는 적지 않는다

`STATUS.md`의 "최근 끝낸 일"에는 작업 commit의 hash를 적었다. commit은 자기 hash를 담을 수 없으므로 작업을 commit한 다음 `STATUS.md`를 고쳐 한 번 더 commit해야 했다. 이제 hash를 적지 않고, main에서 한 일은 `STATUS.md` 수정을 그 작업의 commit에 함께 넣는다. 사용자가 정했다.

이 규칙을 쓰는 repo 7곳에서 `STATUS.md`를 두기 시작한 뒤의 commit을 셌다. 153개 가운데 72개가 `STATUS.md`만 고친 commit이었고, 이 repo에서는 50개 가운데 26개였다. log의 절반 가까이가 작업이 아니라 상태를 고친 기록이었다.

- 규칙은 `user/shared/rules/status-file.md`에 있다. ADR 0176이 정한 "최근 끝낸 일"의 형식에서 hash를 빼고, hash에 관한 ADR 0177의 두 항목과 `STATUS.md`를 따로 commit한다는 ADR 0191의 결정을 바꾼다.
- 다른 branch에서 한 일은 전처럼 main에 merge한 뒤 반영하므로 commit이 따로 생긴다.
- `status-file-stop.py`는 hash가 없는 줄을 통과시킨다. hash가 남아 있는 줄도 통과시키므로 다른 repo의 `STATUS.md`를 한꺼번에 고칠 필요가 없다.

## Considered Options

- **hash를 두고 갱신을 응답이나 세션의 끝에 한 번만 하기**: `STATUS.md`만 고친 commit이 사용자 요청마다 하나꼴이라, 묶어도 거의 줄지 않는다.
- **"최근 끝낸 일" 절을 없애기**: claude.ai에서 folder 연결로 읽을 때 최근에 끝난 일이 한눈에 보이지 않는다.

## Consequences

- 끝낸 일의 commit이 필요하면 `git blame STATUS.md`로 그 줄을 넣은 commit을 찾는다. merge한 뒤 따로 반영한 줄은 작업 commit이 아니라 반영한 commit이 나온다. hash를 지운 옛 줄은 hash를 지운 commit이 나오므로, 원래 hash는 `git log -p -- STATUS.md`에서 찾는다.
- `STATUS.md`만 고치는 commit은 merge한 일이나 새 할 일을 적을 때, 그리고 작업 commit에 빠뜨린 것을 `status-file-stop.py`가 물어서 고칠 때 생긴다. 그 commit에 ADR을 쓰지 않는다는 ADR 0191의 예외는 그대로다.
