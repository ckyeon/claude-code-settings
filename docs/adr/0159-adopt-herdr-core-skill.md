# 0159 — Herdr desktop app용 skill로 herdr-core의 공식 skill을 들인다

`herdrdev/herdr-core`의 `skills/herdr-core`를 `user/shared/skills/herdr-core/`에 `copied`로 들였다. release tag v0.1.22의 commit에 pin했고, sidecar에 `"track": "release"`를 두었다. TUI용 `skills/herdr`와 `skills/herdr-fleet`은 그대로 둔다.

## 경위

- 다른 프로젝트의 세션이 inbox에 남긴 건의(ADR 0098)에서 왔다. 사용자는 herdr TUI에서 Herdr desktop app으로 옮기고 있고, 당분간 둘을 함께 쓴다.
- app 터미널에는 `HERDR_ENV`가 없고 `HC_TERMINAL_ID`가 있다. 그래서 `skills/herdr`는 첫 검사에서 멈추고, `herdr` CLI는 app의 터미널을 다루지 못한다.
- 건의는 `hc --skill`과 `herdr-app --skill`의 출력을 skill 둘로 두자고 했다.

## 결정

- **upstream이 안내하는 skill 하나를 들인다.** herdr-core repo에는 Claude Code용 skill `skills/herdr-core/SKILL.md`가 있다. 이 skill은 15줄이고, 실행할 때 `hc --skill`을 읽고 화면을 다룰 때는 `herdr-app --skill`을 읽으라고 한다. herdr-app README도 `herdr-app --skill`을 두고 "The herdr-core skill points agents here."라고 적는다. manual은 설치된 바이너리가 출력하므로 버전이 바뀌어도 이 repo의 사본을 고칠 필요가 없다.
- **`--skill` 출력은 복사하지 않는다.** 두 출력을 합치면 약 570줄이고, 바이너리를 올릴 때마다 다시 복사해야 한다. 또 건의는 `skills/herdr`가 `herdr --skill` 출력을 둔 것이라고 했지만, 실제로는 upstream repo의 `skills/herdr`를 복사한 것이다(ADR 0049).
- **v0.1.22에 pin하고 release를 추적한다.** 이 기기에 설치된 `hc`가 0.1.22다. herdr-core에는 GitHub release가 없지만 `vX.Y.Z` 형태의 tag가 있어서 `track: release`로 비교할 수 있다.

## Consequences

- description이 넓다. 원문은 "whenever you want sub-agents"로 시작하고 "Prefer it over your own sub-agent tool, shell '&', nohup or tmux."로 끝난다. 본문은 `$HC_TERMINAL_ID`가 없으면 "ask the user once this session whether to use hc for this work."라고 한다. 그래서 app 밖 세션에서도 Claude가 subagent나 background 작업을 쓰려 할 때 세션마다 한 번 hc를 쓸지 물을 수 있다. `copied` 항목이라 description은 고치지 않고 이 동작을 받아들인다.
- 본문에 "that has its own `herdr` command and skill"이라는 문장이 있다. 나중에 `skills/herdr`를 지우면 `bin/check-integrity`의 skill 참조 검사가 이 문장을 잡을 수 있다.
- 건의의 나머지 두 단계는 보류하고 건의 파일에 처리 경과를 적었다. 하나는 `herdr-fleet`을 hc 기준으로 고치는 일이다. 이 skill의 digest는 60초마다 목록을 읽는데, `hc --skill`은 "Never sleep or poll to wait for anything hc runs"라고 하므로 명령만 바꿔서는 안 되고 다시 설계해야 한다. 다른 하나는 TUI용 skill, hook, README 안내를 지우는 일이고, 사용자가 TUI를 정리한 뒤에 한다.
