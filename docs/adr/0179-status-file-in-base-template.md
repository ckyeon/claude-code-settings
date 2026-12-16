# 0179 — 2026-12-17 _base template에 STATUS.md 골격을 넣음

ADR 0176의 규칙은 `STATUS.md`가 있는 repo에만 적용되므로, 새 프로젝트에서는 누군가 이 파일을 만들어야 규칙이 동작한다. 그래서 `project-templates/_base/STATUS.md`에 제목, "갱신" 줄, 여섯 절 제목만 둔다. 절 안의 예시 줄은 넣지 않는다. 예시는 규칙에 이미 있고, 예시 날짜와 hash는 ADR 0178의 Stop hook이 모양 오류로 막는다. 같은 이유로 "갱신" 줄은 `{{TODAY}}` placeholder로 두고, `bin/apply-template`이 적용하는 날의 날짜로 바꾼다.

CLAUDE.md template에는 `@STATUS.md` import를 넣지 않는다. Claude Code는 규칙에 따라 세션을 시작할 때 이 파일을 직접 읽는다(ADR 0176). `apply-project-template` skill은 마무리할 때, `STATUS.md`에 절 제목만 있고 목표와 할 일이 정해지면 Claude가 채운다고 사용자에게 알린다.
