# 0192 — claude.ai 개인 설정의 STATUS.md 절을 사용자가 고친 문구로 맞춘다

사용자가 claude.ai 개인 설정의 "STATUS.md" 절을 고쳤다. `claude-ai/instructions.md`는 그 설정의 선언이므로 같은 문구로 맞춘다. 한국어 글쓰기 절은 그대로다.

- **오래됨의 기준.** "갱신 날짜가 오래되었으면"을 마지막 작업 날짜와의 비교로 바꿨다. 마지막 commit 날짜를 쓰고, commit 기록을 볼 수 없으면 파일 수정일을 쓴다. ADR 0183은 git으로 대조하라는 문장을 넣지 않기로 했는데, 날짜 비교에 한해 이 결정을 바꾼다.
- **자세한 문서.** 그 문서가 다루는 주제로 답하거나 결정할 때는 요약만 보지 말고 문서를 먼저 읽게 했다.
- **handoff.** 사용자가 원할 때가 아니라 handoff skill을 직접 호출할 때 `HANDOFF.md`에 정리한다.
- `STATUS.md`를 Claude Code만 고친다는 결정(ADR 0176, 0182)은 그대로다. "두 agent"는 "Claude Code와 claude.ai의 Claude"로 풀어 썼다.
