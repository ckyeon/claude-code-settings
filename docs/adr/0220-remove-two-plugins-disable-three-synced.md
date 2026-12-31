# 0220 — 2026-12-31 쓰지 않는 plugin 둘을 지우고, claude.ai에서 동기화되는 plugin 셋을 끈다

plugin `commit-commands`와 `claude-md-management`의 선언을 지우고 이 기기에서도 제거했다. 두 plugin은 2026-09 뒤로 쓰지 않았고, 같은 일을 다른 것이 한다.

- `commit-commands`: commit과 push는 Claude가 git으로 직접 하고, PR 본문은 `pr` skill이 맡는다.
- `claude-md-management`: `CLAUDE.md`를 쓰고 고치는 일은 `writing-for-agents` skill이 맡는다.

claude.ai 계정에서 동기화되는 `engineering`, `product-management`, `cowork-plugin-management`는 Claude Code에서 끈다. 셋의 skill 이름과 description은 skill 목록에서 약 2,900자를 차지하는데, 2026-09-01 이후 2번 쓰였다. 목록이 길이 한도를 넘어 다른 skill의 description이 잘리고 있었다. `claude plugin disable <이름>@synced`가 `user/shared/settings.json`의 `enabledPlugins`에 `false`로 적으므로 다른 기기에서도 꺼진다.

## Consequences

- claude.ai에서는 세 plugin이 그대로 켜져 있다. Claude Code에서 다시 쓰려면 `claude plugin enable <이름>@synced`를 실행한다.
- 동기화되는 plugin은 `docs/scope.md`대로 이 repo가 관리하지 않는다. 끈다는 기록만 owned 파일인 `settings.json`에 남는다.
