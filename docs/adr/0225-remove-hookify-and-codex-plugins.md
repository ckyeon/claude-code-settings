# 0225 — 2026-12-31 쓰지 않는 plugin `hookify`와 `codex`를 지운다

plugin `hookify`와 `codex`, 그리고 `codex`만 쓰던 marketplace `openai-codex`의 선언을 지우고 이 기기에서도 제거한다. 쓰지 않는데도 모든 세션에서 두 plugin의 hook이 돌고 있어서 사용자가 지우기로 했다.

- **`hookify`**: 프로젝트의 `.claude/hookify.*.local.md`에 적힌 규칙을 실행하는 plugin인데, 이 기기의 프로젝트에는 규칙 파일이 하나도 없다. 그래도 hook은 tool을 부를 때마다 앞뒤로 돌았다. 2026-10-28부터 12-31까지 세션 기록에 남은 것만 7만 번이 넘고, 출력은 모두 빈 `{}`였다.
- **`codex`**: 이 plugin이 부르는 `codex` 명령이 PATH에 없다. 직접 쓴 기록도 2026-06-01의 `/codex:setup` 한 번뿐이다.

`codex`를 들인 ADR 0004의 결정이 여기서 끝난다. `hookify`를 들인 결정은 ADR로 적은 적이 없다. 두 plugin 때문에 있던 내용도 함께 고친다.

- `docs/SECRETS.md`에서 OpenAI 로그인을 뺀다. ADR 0077이 적은 secret 다섯 개 가운데 하나다.
- `docs/PROVENANCE.md`의 plugin 선언 예시를 `hookify`에서 `clangd-lsp`로 바꾼다. third-party marketplace를 다루는 설명은 다음에 선언할 plugin에도 필요하므로 남긴다.
- `evals/run.py`가 하위 process의 환경에서 `CODEX_COMPANION_`으로 시작하는 변수를 빼던 조건을 지운다(ADR 0091). 이 변수는 `codex`의 hook만 만든다.

## Consequences

- 이 repo가 user scope에서 켜는 plugin이 없어졌다. `install.sh`가 출력하는 `/plugin install` 줄은 모두 project scope용이다.
- 지우기 전에 시작한 세션은 그대로 동작한다. plugin 파일이 cache에 적어도 14일은 남아 있어서 두 plugin의 hook도 계속 돈다. 세션을 다시 시작하거나 `/reload-plugins`를 실행하면 멈춘다.
- 다른 Mac에서 이 commit을 받으면 두 plugin과 marketplace가 꺼진 채로 남는다. 그 Mac에서 `claude plugin uninstall hookify@claude-plugins-official`과 `claude plugin marketplace remove openai-codex`를 실행하면 지워진다. 둘째 명령은 `codex`도 함께 지운다. commit을 받기 전에 실행하면 `settings.json`이 바뀌어 `git pull`이 멈춘다.
- `codex`를 다시 쓰려면 Codex CLI부터 설치하고, `claude plugin marketplace add openai/codex-plugin-cc`와 `claude plugin install codex@openai-codex`를 실행한 다음 선언을 다시 만든다.
