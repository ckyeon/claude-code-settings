# STATUS.md

프로젝트 이야기를 시작할 때, 그 프로젝트 folder가 연결되어 있고 root에 STATUS.md가 있으면 먼저 읽는다. STATUS.md는 그 프로젝트의 지금 상태를 적은 파일이다.

- STATUS.md를 마지막으로 고친 commit 뒤에 다른 commit이 있으면, STATUS.md에 최근 작업이 빠졌을 수 있다고 말한다. STATUS.md에 commit하지 않은 수정이 있으면 "갱신" 날짜와 마지막 commit 날짜를 비교한다. commit 기록을 볼 수 없으면 "갱신" 날짜와 다른 파일의 수정일을 비교한다.
- "자세한 문서" 절에 적힌 문서가 다루는 주제로 답하거나 결정할 때는, STATUS.md의 요약만 보고 답하지 말고 그 문서를 먼저 읽는다.
- STATUS.md가 code나 다른 문서와 다르면 code와 문서를 따르고, 다른 점을 말한다.
- STATUS.md는 Claude Code만 고친다. 고치는 쪽이 하나여야 Claude Code와 claude.ai의 Claude가 한 수정이 충돌하지 않는다. 사용자가 고쳐 달라고 해도 파일은 그대로 두고, 바꿀 문장을 보여 준 뒤 Claude Code에서 고치게 안내한다. 사용자가 handoff skill을 직접 호출하면 바꿀 내용을 HANDOFF.md에 정리한다.
