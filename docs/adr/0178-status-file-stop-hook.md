# 0178 — 2026-12-17 STATUS.md의 갱신과 모양을 user scope Stop hook으로 확인함

ADR 0176의 규칙만으로는 갱신을 놓칠 수 있다. 옮기기 전의 HANDOFF.md 하나는 27 commit 동안 고쳐지지 않아서, 이미 풀린 일이 열린 일로 남아 있었다. 그래서 `user/shared/hooks/status-file-stop.py`를 user scope Stop hook으로 둔다. 이 hook은 cwd가 git repo 안이고, root에 `STATUS.md`가 있고, 현재 branch가 main이나 master일 때만 동작한다. 그 밖의 세션에서는 아무것도 하지 않는다.

- 갱신: `STATUS.md`를 마지막으로 바꾼 commit 뒤에 commit이 있으면, 반영할 것이 있는지 Claude에게 묻는다. 묻는 내용은 오류가 아니므로 `additionalContext`로 보낸다. 같은 HEAD에서는 한 번만 묻는다. 물어본 HEAD는 git 디렉터리 안의 `status-file-asked` 파일에 적고, 이 파일은 commit되지 않는다. `STATUS.md`가 working tree에서 고쳐져 있거나 아직 commit되지 않았으면 묻지 않는다.
- 모양: 제목, "갱신" 줄, 여섯 절의 이름과 순서, 한 단계 목록, "최근 끝낸 일" 줄의 형식과 10줄 상한, 4,000자 상한을 본다. 틀리면 `decision: "block"`으로 고칠 때까지 막는다. 같은 응답 안에서 이미 한 번 막았으면(`stop_hook_active`) 사용자에게 알리기만 하고 끝내게 둔다.

모양 검사는 research(`docs/research/status-file-sections.md` §5.5)의 권고를 따른다. Anthropic은 model이 Markdown보다 JSON을 함부로 덮어쓰는 일이 적다고 보고했다. 여기서는 Markdown을 유지하는 대신 모양을 script로 지킨다. 옮긴 세 파일은 모두 이 검사를 통과했다.

## Considered Options

- 같은 HEAD에서도 응답이 끝날 때마다 묻기: 이 repo의 `check-integrity` Stop hook은 `stop_hook_active`로 한 응답 안에서만 다시 막지 않는다. 같은 방식으로 하면, 할 일과 관계없는 commit 뒤에 Claude가 "고칠 것 없음"으로 답해도 다음 응답 끝에서 또 묻는다. 그날 이미 "갱신" 날짜를 고쳤다면 날짜를 바꿔서 끝낼 수도 없다.
- "갱신" 줄에 반영한 commit hash를 적고 그 뒤의 commit만 보기: 고칠 것이 없어도 hash만 바꾸는 commit이 하나씩 더 생긴다.
- skill로 만들어 사용자가 부를 때만 갱신하기: 할 일 하나마다 반영한다는 기준을 사용자가 기억해야 한다.
