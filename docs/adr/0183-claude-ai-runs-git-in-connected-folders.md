# 0183 — 2026-12-17 claude.ai가 연결 folder에서 git을 쓴다는 관찰로 STATUS.md의 전제를 바로잡음

ADR 0176은 claude.ai가 folder 연결로 파일 내용만 읽고 commit history는 보지 못한다고 적었다. 이 전제는 문서에서 확인한 사실이 아니라 추론이었다. 문서는 git에 대해 말하지 않았고, `docs/research/anthropic-repo-access.md` 6.1절은 파일을 하나씩 가져온다는 설명을 보고 `git log`는 안 될 것이라고 짐작했다. 2026-12-17에 claude.ai에서 시험해 보니 이 추론이 틀렸다. 사용자가 대화의 tool 단계에서 git 명령이 실행된 것을 확인했다. 그 대화는 `STATUS.md`에 없는 commit과, 아직 commit되지 않은 `STATUS.md` 수정을 정확히 말했다. 명령은 Mac에서 Claude desktop app이 띄운 Linux VM 안에서 돌았다. Mac의 VM 프로세스가 `~/Library/Application Support/Claude/vm_bundles/claudevm.bundle`의 disk image를 열고 있었다. 연결 folder는 이 VM에 `coworkd`의 FUSE로 읽기와 쓰기가 되게(`rw`) mount되어 있었고, VM에서 돌린 `git status`가 Mac에 있는 `.git/index`를 고쳤다. 이 관찰은 조사 문서 6.1절이 인용한 "tasks you start in a conversation run in the cloud"와 맞지 않는다.

`STATUS.md`를 두는 결정은 그대로다. git log에는 한 일만 남고, 지금 상태, 다음 할 일, 결정의 이유는 남지 않기 때문이다. 그래서 `user/shared/rules/status-file.md`가 내세우던 이유를 "git log에는 한 일만 남으므로"로 바꾸고, 두 조사 문서에는 날짜를 붙인 정정을 더했다. ADR 0176은 당시의 기록이므로 고치지 않는다.

이 전제에 기대던 판단 셋은 이렇게 다뤘다.

- "갱신" 줄: 그대로 둔다. git을 돌리지 않고 파일만 읽는 쪽에는 이 줄이 마지막으로 고친 날을 알려 주는 유일한 표시다. Stop hook도 이 줄의 모양을 본다.
- "최근 끝낸 일": 그대로 둔다. 이 절이 주로 claude.ai를 위한 것이라는 이유는 약해졌다. 그러나 commit 단위가 아닌 할 일 단위로 한 줄씩 요약하고, 할 일을 끝낼 때는 어차피 "다음 할 일"을 고치므로 더 드는 품이 적다.
- claude.ai가 commit hash를 확인하지 못한다는 판단: 이제 확인할 수 있다. 바꿀 것은 없다.

`claude-ai/instructions.md`에는 git으로 `STATUS.md`를 대조하라는 문장을 넣지 않았다. 첫 시험에서 claude.ai는 시키지 않아도 "문서와 git 기록을 맞춰 볼게요"라고 하고 대조했다.
