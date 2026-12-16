# 0176 — 2026-12-16 프로젝트 상태를 repo root의 STATUS.md에 두고 Claude Code가 고친다

claude.ai에서 대화할 때 Claude Code 쪽 프로젝트의 진행 상황을 알기 어려웠다. 그래서 각 프로젝트 repo의 root에 `STATUS.md`를 두고 지금 상태만 적는다. 이 파일은 Claude Code가 고치고, claude.ai는 데스크톱 앱의 folder 연결로 읽기만 한다. user scope 규칙 `user/shared/rules/status-file.md`가 언제 읽고 고치는지와 어떻게 쓰는지를 정한다. 이 규칙은 `STATUS.md`가 있는 repo에서만 적용되므로, 파일이 없는 프로젝트에는 영향이 없다. 용어는 `GLOSSARY.md`의 "맥락 파일"과 "handoff 문서"로 정했다.

근거 조사는 `docs/research/`의 세 파일에 있다.

- `anthropic-repo-access.md`: claude.ai와 Claude Code가 repo를 어떻게 읽는지 정리했다. claude.ai의 GitHub 연동과 folder 연결은 파일 내용만 읽고 commit history는 보지 못한다. 그래서 git log에만 있는 상태는 claude.ai에 전해지지 않는다.
- `hermes-repo-access.md`: Hermes Agent는 한 종류의 지시 파일만 읽고 `STATUS.md`를 자동으로 읽지 않는다. Hermes는 주로 쓰는 agent가 아니므로 이 결정에서 고려하지 않았다.
- `status-file-sections.md`: 절 구성과 위험을 조사했다. 이 조사의 §5.1을 보고, 처음 정했던 CLAUDE.md의 `@STATUS.md` import를 버렸다. 그래서 이 파일 앞머리에 적힌 전제 가운데 import 부분은 이제 맞지 않는다.

## 정한 내용

- 파일에는 지금 상태만 사실로 적는다. 작업 지시는 CLAUDE.md와 규칙에 둔다.
- 절은 목표, 지금 상태, 다음 할 일, 정한 것, 최근 끝낸 일, 자세한 문서의 여섯 개다. 이름과 순서를 고정하고 하위 절을 두지 않는다. 맥락 파일로 쓰던 기존 HANDOFF.md들에서는 하위 절과 결정 기록이 쌓여, 지금 상태가 파일의 0~17%만 차지했다.
- "최근 끝낸 일"은 날짜, 한 줄 요약, commit hash로 적는다. 그보다 앞의 기록은 git log에 맡긴다.
- main branch에서만 고치고, hash는 main에 들어간 commit의 것을 적는다. 그래야 rebase나 squash merge로 hash가 바뀌어도 맞는다.
- Claude Code는 세션을 시작할 때 이 파일을 직접 읽는다. `STATUS.md`가 git log나 code와 다르면 git log와 code를 따른다.
- 프로젝트 상태는 auto memory의 `project` memory 대신 `STATUS.md`에 적는다. 단, 공개 repo에서 공개할 수 없는 상태는 auto memory에 둔다.
- 한 파일은 프로젝트 하나만 다룬다. repo가 없는 일은 claude.ai Projects로 다루고, 이 규칙의 범위 밖이다.

## Considered Options

- 공유 메모리 제품(ai-memory)을 쓰기: 제품이 빠르게 바뀌고, 기본 설정에서는 Claude의 답변이 저장되지 않는다.
- 기존 `HANDOFF.md`를 계속 고쳐 쓰기: claude.ai의 handoff skill이 한 번 넘기는 계획에 같은 이름을 쓴다. 기존 파일 가운데 두 개는 결정과 확인한 사실이 쌓여 149KB와 32.8KB까지 커진 뒤 주제별 파일로 나뉘었다.
- CLAUDE.md에 `@STATUS.md` import를 두기: import한 내용은 지시와 같은 자리로 들어간다. Xu와 Wu(2026, arXiv 2610.30571)의 실험에서는 낡은 instruction 파일과 code가 다를 때 agent 선택의 90.1%가 낡은 파일을 따랐다. 직접 읽으면 내용이 tool 출력으로 들어온다. 대신 규칙을 놓치면 읽지 않는 위험이 있으며, 이 위험은 구현 뒤에 확인한다.
- claude.ai도 고치고 push하기: 고치는 쪽을 Claude Code 하나로 두어야 충돌이 없다. claude.ai에서 생긴 변경은 handoff skill로 `HANDOFF.md`에 정리해 넘긴다.
- 파일 이름을 `CONTEXT.md`나 `AGENTS.md`로 하기: `setup-matt-pocock-skills`는 `CONTEXT.md`를 `GLOSSARY.md`로 바꾸자고 제안한다. `AGENTS.md`는 agent에게 주는 지시를 담는 파일이다.

## Consequences

이 ADR은 규칙만 넣는다. 다음 일은 각각 ADR을 따로 쓴다.

- 기존 HANDOFF.md 세 개를 `STATUS.md`로 옮기는 일은 각 repo의 세션이 이 규칙에 따라 한다. 옮긴 결과를 재서 크기 상한과 "최근 끝낸 일" 개수를 정하고 규칙에 더한다.
- user scope Stop hook을 더한다. main에서 `STATUS.md`보다 새 commit이 있으면 HEAD마다 한 번 묻고, 모양이 틀리면 고칠 때까지 막는다.
- `_base` template에 `STATUS.md` 골격을 넣는다.
- claude.ai 개인 설정에 넣을 내용 전체를 `claude-ai/instructions.md`로 선언한다.
