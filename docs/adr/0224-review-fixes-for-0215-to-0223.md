# 0224 — 2026-12-31 ADR 0215부터 0223까지의 변경을 다시 검토해 고친다

같은 날 한 변경 아홉 건을 여덟 갈래로 나눠 다시 검토했다. 문서의 문장과 숫자를 기록, code, 공식 문서와 견주어 맞는 지적만 고쳤다. 아홉 건의 결정은 바뀌지 않았다.

## 동작을 고친 것

- **`status-file.md`**: 작업을 이미 commit했거나 새 할 일만 적을 때 `STATUS.md`를 어떻게 commit하는지가 빠져 있었다. 이때는 그 프로젝트의 commit 규칙에 따라 따로 commit한다. "commit되지 않았다"고 적은 말은 그 변경을 commit할 때 지운다.
- **`CLAUDE.md`**: `STATUS.md`만 고치는 commit은 묻지 않고 한다는 허락을 되살렸다. ADR 0215를 반영하면서 빠졌다.
- **`edit-by-transcript`의 `render.py`**: 실행할 때마다 `edit/clips/`를 통째로 지웠다. video template은 그 폴더를 생성물 자리로 정해 두었지만, user scope의 skill은 어느 폴더에서나 쓰이므로 사용자가 거기에 둔 영상까지 지울 수 있었다. 이제 script가 만든 파일만 지운다.
- **`ffmpeg-recipes`와 `edit-by-transcript`**: 영상이 git에서 무시되는지를 `git status` 대신 `git check-ignore -v`로 확인한다. `git status`는 추적하지 않는 폴더를 한 줄로 줄여 보여 주므로, 그 안의 영상이 무시되는지 알 수 없다.
- **`apply-project-template`**: Remotion `create-video` 안내(ADR 0097)를 되살렸다. 이제 어느 template에도 없는 skill과 `extraKnownMarketplaces`를 읽으라는 말은 뺐다.
- **MCP server를 기록하는 `bin/adopt` 예시**: `docs/PROVENANCE.md`와 `user/shared/mcp/README.md`의 명령이 줄 가운데의 주석에서 끊겼다. ADR 0222가 `CLAUDE.md`에 있던 되는 명령을 지워서, 바르게 적힌 예시가 남지 않았다.

`bin/check-integrity`가 이름만 적은 `/teach`를 통과시키는 동작(ADR 0217)에는 시험을 더했다.

## 기록을 고친 것

ADR 0215부터 0222까지의 본문에서 틀린 숫자와 빠진 ADR 번호, 확인되지 않은 문장을 고쳤다. 가장 크게 틀린 것은 ADR 0219다. 근거로 든 Next.js 문서가 작업 절차에는 skill을 권한다는 점과, 지운 skill 하나를 2026년 5월에 쓴 기록이 빠져 있었다.

## Consequences

- commit `d65f753`의 메시지에는 이 template으로 만든 프로젝트에서 그 skill들을 쓴 적이 없다는 문장이 남는다. 위의 2026년 5월 기록과 맞지 않는 문장이지만, 옛 commit을 다시 쓰면 그동안 working tree가 옛 상태로 돌아가는데, 그 파일들은 실행 중인 세션에 바로 적용되므로 고치지 않는다.
- `STATUS.md`를 고친 것과 같은 초에 commit하면서 그 수정을 빠뜨리면 hook이 묻지 않는다. 다음 commit 뒤에는 묻게 되므로 그대로 둔다.
