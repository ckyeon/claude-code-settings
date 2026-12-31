# 0236 — 2026-12-31 ADR 0225부터 0235까지의 변경을 검토해 찾은 것을 고친다

변경을 만든 세션과 따로, agent 네 명이 commit을 하나씩 반박했다. 지적을 다시 재현해 보고 맞는 것만 고친다.

**git guard hook.** ADR 0231의 표와 다르게 판정하는 명령이 있었다.

- 막아야 하는데 통과하던 것 가운데 둘은 ADR 0231에서 생겼다. `D=(src docs); git restore $D`처럼 배열에 담은 폴더와, `(cd docs && ls); cd api && git restore core`처럼 subshell이 끝난 뒤 옮겨 간 곳의 폴더다.
- 나머지는 전부터 있었다. `(cd sub && git reset --hard)`처럼 괄호가 붙은 명령, `LANG=C git reset --hard`, `\`로 이은 다음 줄에 `--hard`나 폴더를 적은 명령, `--pathspec-from-file`로 목록을 넘긴 명령이다.
- `git restore 'app/[id]/page.tsx'`는 파일 하나를 적었는데도 막혔다. git은 이 이름의 파일과 함께 glob으로 맞는 `app/i/page.tsx`도 되돌린다. 그래서 그 이름의 파일이 있고 glob으로 맞는 다른 파일이 없을 때 통과시킨다.
- 거절 메시지를 따라도 막히는 데가 있었다. `git diff --name-only`는 모두 stage한 파일을 보여 주지 않으므로 `git status --short`로 바꾼다. `git restore`가 stage한 변경을 남긴다는 것과, `git switch`가 ignore된 파일을 덮어쓸 수 있다는 것도 적는다.

`\`로 이은 줄을 읽지 않기로 한 ADR 0231의 선택은 여기서 바뀐다. 코드를 늘리지 않으려던 것인데 치환 하나로 되고, commit을 적지 않았으면 막힌다는 설명도 `git checkout \` 다음 줄에 `-- src/`를 적으면 맞지 않았다.

**`uninstall.sh`의 안내.** ADR 0235는 template에서만 켜는 plugin의 설치 명령만 고쳤다. 지우는 명령은 `/plugin uninstall`로 남아 있었는데, 같은 이름을 shell에서 user scope로 지우면 project scope에 설치된 plugin이라며 실패한다. 이제 프로젝트 폴더에서 실행할 `claude plugin uninstall <plugin>@<marketplace> --scope project`를 출력한다.

**문서.** ADR 0225, 0228, 0230, 0231, 0235에서 틀리거나 두 가지로 읽히는 문장을 고치고, 다른 Mac에 남는 것을 지우는 명령을 더한다. `CLAUDE.md`와 `docs/scope.md`는 plugin을 `/plugin install`로 설치한다고 적어서, `install.sh`가 출력하는 명령을 쓰라고 고친다.

## Considered Options

- **`git reset --keep`도 통과시키기**: 이 명령은 옮겨 갈 commit과 겹치는 변경이 있으면 스스로 멈추므로 막을 이유가 약하다. 그러나 ADR 0231의 표에 없는 규칙이라, 사용자가 정할 때까지 지금처럼 막는다.
- **`then`이나 `do` 뒤의 git 명령도 읽기**: `for f in a.ts b.ts; do git restore "$f"; done`처럼 이름을 하나씩 적은 명령까지 막힌다.
- **`edit-by-transcript`의 자막 문제도 고치기**: `render.py --subtitles`가 whisper 전사에서 맞는 문장을 찾지 못해 단어를 빠뜨릴 때가 있다. 전부터 있던 문제라서 이 변경에 넣지 않고 `STATUS.md`에 적는다.

## Consequences

- 기록된 Bash 호출 20,472건 가운데 판정이 바뀌는 것은 하나다. 대괄호가 든 파일 이름을 하나씩 적었다가 막힌 명령이 이제 통과한다.
- 임시 repo에서 명령 42개를 실제로 실행해, 적지 않은 파일이 사라졌는지와 판정을 견주었다. 어긋난 것은 `git reset --keep`과 아래 한계뿐이다.
- 다음 명령은 전처럼 통과하고 변경이 사라질 수 있다. `then`이나 `do` 바로 뒤의 git 명령, `git checkout HEAD src`와 `git checkout src`, `cd "$(...)"`로 옮긴 곳의 폴더를 `/` 없이 적은 명령이다. hook이 경로를 잘못 읽으면 파일로 보고 통과시키므로, 여기에 적지 않은 드문 명령도 있을 수 있다.
- 지운 파일을 되살릴 때 그 이름에 대괄호가 있으면 디스크에서 찾을 수 없어 여전히 막힌다.
