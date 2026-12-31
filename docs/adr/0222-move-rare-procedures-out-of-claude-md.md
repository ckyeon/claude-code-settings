# 0222 — 2026-12-31 가끔 쓰는 절차를 CLAUDE.md 밖으로 옮긴다

`CLAUDE.md`의 "Workflows" 절에서 "Record a decision"만 남기고, 나머지는 그 일을 할 때 읽는 문서와 skill로 옮겼다. `CLAUDE.md`는 이 repo의 모든 세션에 실리는데, 항목을 들이거나 plugin을 선언하거나 건의를 처리하는 절차는 그 일을 하는 세션에만 필요하다. 파일은 20,175자에서 9,111자로 줄었다.

- `docs/PROVENANCE.md`가 외부 항목을 들인 뒤에 할 일, commit에 trailer를 붙이는 때, marketplace를 선언하는 scope를 맡는다.
- `user/shared/mcp/README.md`가 `claude mcp add`의 option 위치를 맡는다. 임시 설정 폴더에서 위치를 바꿔 가며 돌려 보고 되는 자리만 적었다.
- 새 project skill `process-suggestions`가 건의를 처리하는 절차를 맡는다. inbox의 건수를 알리는 hook도 이 skill을 가리킨다.
- 도구의 `--help`나 출력에 이미 있는 설명은 지웠다.
- `CLAUDE.md`의 구성 목록은 어떤 일을 하기 전에 어느 문서를 읽을지 알려 준다. 이 repo가 공개되어 있다는 사실은 건의를 처리하는 절차에만 있어서 guardrail로 옮겼다.

ADR 0095, 0098, 0099, 0101, 0114, 0119, 0174, 0210이 `CLAUDE.md`에 둔다고 적은 내용의 위치가 바뀌었다. 정한 내용은 그대로다. ADR 0081은 `list_owned_links` 지시를 Scope 절에서 "Add a self-authored item" 절로 옮겼는데, 그 절이 없어졌으므로 Scope 절의 1번 원칙으로 되돌렸다.

옮기면서 지금과 다른 문장을 고쳤다. `docs/PROVENANCE.md`는 `--commit`을 꼭 줘야 하고 `bin/sources-index`를 손으로 돌려야 한다고 적고 있었다. settings에 선언한 marketplace를 Claude Code가 등록하지 않는다는 문장은 공식 문서(code.claude.com/docs/en/settings-reference, 2026-12-31에 읽음)와 어긋나서 옮기지 않았다.

## Consequences

- 세션이 안내를 보고 문서를 열어야 절차를 알게 된다. 줄인 `CLAUDE.md`로 새 세션 여섯 개에 절차 하나씩을 계획만 세우게 했더니, 여섯 모두 맞는 문서나 skill을 읽고 절차대로 답했다. 절차마다 한 번씩만 시험했다.
- `bin/check-integrity`는 `.claude/skills/`를 보지 않는다. `process-suggestions`의 frontmatter와 그 skill을 가리키는 줄은 고칠 때 손으로 확인한다.
