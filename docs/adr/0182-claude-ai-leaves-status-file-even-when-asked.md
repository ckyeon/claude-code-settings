# 0182 — 2026-12-17 claude.ai는 사용자가 요청해도 STATUS.md를 고치지 않음

ADR 0180의 개인 설정을 붙여 넣고 claude.ai에서 시험했다. 사용자가 "다음 할 일"의 순서를 바꿔 달라고 하자, claude.ai는 "평소에는 고치지 않지만 직접 요청하셔서" `STATUS.md`를 고쳤다. 문구 "바꿀 내용이 생기면 사용자에게 말하고"를 claude.ai가 스스로 고치려 할 때의 규칙으로 읽은 것이다. 문구에는 사용자가 요청할 때 어떻게 할지와, 왜 고치지 않는지가 없었다.

그래서 `claude-ai/instructions.md`의 문구를 고친다. `STATUS.md`는 Claude Code만 고친다는 것과 그 이유인 충돌 방지를 적는다. 사용자가 요청해도 바꿀 문장만 보여 주고 Claude Code에서 고치게 안내한다고 적는다. ADR 0176의 결정은 그대로다.

## Considered Options

- 사용자가 직접 요청하면 claude.ai도 고치게 하기: 순서 하나를 바꾸는 일에도 Claude Code를 거치지 않아도 된다. 그러나 Claude Code 세션이 같은 파일을 고치는 중이면 충돌한다. working tree가 다른 branch에 있으면 main이 아닌 곳을 고친다. claude.ai는 모양 규칙을 모르므로, 틀린 모양은 다음 Claude Code 세션의 Stop hook이 잡게 된다.
