# 0241 — 2027-01-01 설정 `skipDangerousModePermissionPrompt`를 지운다

`user/shared/settings.json`에서 `skipDangerousModePermissionPrompt`를 지운다. 이 설정은 세션이 권한 확인을 모두 건너뛰는 `bypassPermissions` 모드로 들어가기 전에 나오는 확인 창을 없앤다. 사용자가 지우기로 했다.

이 기기에 남아 있는 세션 기록(2026-10-28부터 2027-01-01까지)에 이 모드를 쓴 세션은 없다. 평소에는 `auto` 모드를 쓴다. 쓰지 않는 모드의 확인 창을 꺼 두면, 실수로 그 모드로 들어갈 때 막을 것이 없다.

## Consequences

- 이 모드로 처음 들어갈 때 확인 창이 한 번 나온다. [공식 문서](https://code.claude.com/docs/en/permission-modes)에 따르면 거기서 동의할 때 Claude Code가 이 설정을 `~/.claude/settings.json`에 다시 적는다. 그 파일은 이 repo로 이어진 link이므로, 동의하면 이 repo에 변경이 생긴다.
- 이 설정이 없으면 `claude --bg --permission-mode bypassPermissions`는 거절된다.
