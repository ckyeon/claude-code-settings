# 0180 — 2026-12-17 claude.ai 개인 설정 전체를 claude-ai/instructions.md로 선언함

ADR 0176에 따라 claude.ai는 연결된 프로젝트 folder의 `STATUS.md`를 읽기만 한다. claude.ai가 그렇게 하도록, 모든 대화에 적용되는 개인 설정(Settings > Your Claude > Instructions)에 문구를 넣는다. 이 개인 설정에는 그전부터 `user/shared/rules/korean-writing.md`의 사본이 들어 있었다. 그런데 이 사본은 어디에도 선언되지 않아서, 규칙이 바뀌어도 알려 주는 것이 없었다. 그래서 개인 설정 전체를 `claude-ai/instructions.md`에 두고, 사용자가 그 내용을 붙여 넣는다. 범위 등급은 claude.ai skill과 같은 declared다.

- "STATUS.md" 절: 프로젝트 이야기를 시작할 때 연결된 folder root의 `STATUS.md`를 먼저 읽는다. 오래된 날짜는 말하고, code나 문서와 다르면 code와 문서를 따른다. 파일은 고치지 않는다. 바꿀 내용이 있으면 사용자에게 말하고, 사용자가 원하면 handoff skill로 `HANDOFF.md`에 정리한다. claude.ai의 handoff skill은 사용자가 이름으로 부를 때만 쓰게 되어 있으므로 "사용자가 원하면"을 붙였다.
- "한국어 글쓰기" 절: `korean-writing.md`의 사본이다. `claude-ai/copies.json`에 `korean-review`의 사본처럼 선언해서, 원본과 달라지면 `bin/check-integrity`가 실패한다. 프로젝트 용어집 절은 그 프로젝트의 파일을 가리키므로 뺐고, 날짜가 붙은 전례 괄호도 뺐다. `korean-review`가 빼는 영어와 en-dash 부분은 남겼다. claude.ai는 영어로도 쓰기 때문이다.

## Considered Options

- 개인 설정에서 한국어 규칙을 빼고 `STATUS.md` 문구만 두기: claude.ai에서 이 규칙이 항상 적용되는 곳은 개인 설정뿐이다. `korean-review` skill은 글을 리뷰할 때만 불린다.
- `STATUS.md` 문구만 선언하고 한국어 사본은 지금처럼 두기: 사본이 계속 원본과 따로 놀게 된다.
