# 0163 — Slides 미리보기용 Playwright와 Chromium을 type이 찾는 `/opt` 경로에 설치한다

다른 프로젝트 세션이 inbox에 남긴 건의를 바꿔서 받아들였다. claude.ai의 Slides artifact type은 deck을 고친 다음 Playwright로 미리보기를 찍는다. 이 기기에는 그 type이 찾는 Playwright와 Chromium이 없어서 Claude가 미리보기를 건너뛰고 확인을 사용자에게 넘겼다.

Slides type의 `artifact-type/reference/viewer.md`는 둘을 다음 자리에서 찾고, 없으면 미리보기를 건너뛴다.

> "Load Playwright by full path from the computer's own install, such as `/opt/node-tools/node_modules`, never a project's `node_modules`. Launch its Chromium, `CHROMIUM_PATH` or one in `/opt/pw-browsers`"

- **결정:** Playwright는 `/opt/node-tools`에, Chromium은 `/opt/pw-browsers`에 설치한다. `README.md` § "Scope"에 declared 항목으로 넣고 설치 명령을 함께 적는다. `settings.json`은 고치지 않는다.
- **건의 원안과 다른 점:** 건의는 Playwright를 홈 아래 고정 경로에 둘 수도 있다고 했고, `settings.json`의 `env`에 `CHROMIUM_PATH`를 넣자고 했다. 받아들이지 않은 이유는 셋이다.
  - viewer.md가 이름을 든 두 경로에 두면 Claude가 rule이나 `env` 없이 찾는다. 홈 아래에 두면 그 경로를 알려 줄 rule이 하나 더 필요하다.
  - `user/shared/settings.json`은 Linux에도 symlink된다. 거기 넣은 macOS 경로는 Linux에서 틀린 값이 된다.
  - 건의가 값으로 든 Chromium은 Playwright 기본 cache(`~/Library/Caches/ms-playwright`)에 다른 프로젝트가 받아 둔 것이다. 그 프로젝트가 Playwright를 올리면 지워질 수 있고, `/opt/node-tools`의 Playwright와 버전이 맞는다는 보장도 없다.
- **건의의 대안**인 "Claude in Chrome으로 열어 확인하라"는 rule은 두지 않았다. 사용자가 Playwright 쪽을 골랐다.

## 검증

`/opt`의 두 폴더는 사용자가 `sudo`로 만들었다. Playwright 1.65.1을 설치하고 `chromium-1255`를 받았다. 그다음 viewer.md의 조건대로 JavaScript를 끄고 `/opt/pw-browsers`의 Chromium을 `executablePath`로 띄워 1920×1080 screenshot을 찍었고, 글자가 제대로 그려졌다. 실제 Slides deck의 미리보기는 아직 돌려 보지 않았다.

## Consequences

- Playwright 버전마다 받는 Chromium build가 다르다. `/opt/node-tools`의 Playwright를 올리면 브라우저 설치 명령을 다시 실행해야 한다.
- `bin/check-machine`은 이 설치를 검사하지 않는다. 같은 방식으로 적은 ego-browser와 herdr session hook도 검사하지 않는다.
