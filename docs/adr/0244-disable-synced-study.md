# 0244 — 2027-01-01 claude.ai에서 동기화되는 `study`를 Claude Code에서 끈다

claude.ai 계정에서 동기화되는 skill `study`를 Claude Code에서 끈다. 학습을 이끄는 일은 `teach` skill이 맡는다(ADR 0237). 이 기기에 남아 있는 2026-11-17 이후의 세션 기록에서 `study`를 쓴 적이 없다.

ADR 0220과 같은 방법으로 `claude plugin disable study@synced`를 실행했다. 이 명령이 `user/shared/settings.json`의 `enabledPlugins`에 `false`로 적으므로 다른 기기에서도 꺼진다.

## Consequences

- claude.ai에서는 그대로 쓸 수 있다. Claude Code에서 다시 쓰려면 `claude plugin enable study@synced`를 실행한다.
