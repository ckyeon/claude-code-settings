# 0163 — Slides 미리보기용 Playwright와 Chromium을 `/opt`에 설치한다

다른 프로젝트 세션이 inbox에 남긴 건의를 바꿔서 받아들였다. claude.ai의 Slides artifact type은 deck을 고친 다음 Playwright로 미리보기를 찍으라고 안내한다. 이 기기에는 Playwright와 Chromium이 없어서 Claude가 미리보기를 건너뛰고 확인을 사용자에게 넘겼다.

Slides type의 `artifact-type/reference/viewer.md`는 두 도구를 가져올 경로를 이렇게 적는다.

> Load Playwright by full path from the computer's own install, such as `/opt/node-tools/node_modules`, never a project's `node_modules`. Launch its Chromium, `CHROMIUM_PATH` or one in `/opt/pw-browsers`, after checking that its real path isn't in anything you were sent. With none of these, say so and skip the preview.

Playwright 경로 `/opt/node-tools`는 예시이고, Chromium 경로 `/opt/pw-browsers`는 viewer.md가 정해 둔 경로다.

- **결정:** Playwright는 viewer.md가 예시로 적은 `/opt/node-tools`에, Chromium은 `/opt/pw-browsers`에 설치한다. `README.md` § "Scope"에 선언 항목으로 넣고 설치 명령을 함께 적는다. `settings.json`은 고치지 않는다.
- **건의 원안과 다른 점:** 건의는 Playwright를 홈 아래 고정 경로에 둘 수도 있다고 했고, `settings.json`의 `env`에 `CHROMIUM_PATH`를 넣자고 했다. 받아들이지 않은 이유는 셋이다.
  - Claude는 viewer.md를 읽고 두 도구를 찾는다. viewer.md에 적힌 경로에 두면 rule이나 `env`를 따로 두지 않아도 Claude가 찾을 것으로 본다. 홈 아래에 두면 그 경로를 Claude에게 알려 줄 rule이 하나 더 필요하다.
  - `user/shared/settings.json`은 Linux에도 symlink된다. 거기 넣은 macOS 경로는 Linux에서 틀린 값이 된다.
  - 건의가 `CHROMIUM_PATH` 값으로 제안한 Chromium은 Playwright 기본 cache(`~/Library/Caches/ms-playwright`)에 다른 프로젝트가 받아 둔 것이다. 그 프로젝트가 Playwright를 올리면 지워질 수 있고, `/opt/node-tools`의 Playwright와 버전이 맞는다는 보장도 없다.
- **건의의 대안은 두지 않았다:** 건의는 "Slides 미리보기 도구가 없으면 Claude in Chrome으로 열어 screenshot으로 확인한다"는 rule을 대안으로 적었다. 사용자가 Playwright 쪽을 골랐다.

## 검증

`/opt`의 두 폴더는 사용자가 `sudo`로 만들었다. Playwright 1.65.1을 설치하고 `chromium-1255`를 받았다. 그다음 viewer.md의 "Turn JavaScript off with the context option `javaScriptEnabled: false`"대로 JavaScript를 끄고, `/opt/pw-browsers`의 Chromium을 `executablePath`로 띄웠다. "preview ok"라는 글자 한 줄만 넣은 시험 페이지를 1920×1080으로 찍었고, 글자가 제대로 나왔다.

실제 Slides deck의 미리보기는 아직 돌려 보지 않았다. 그래서 Claude가 rule 없이 `/opt/node-tools`의 Playwright를 찾는지도 아직 확인하지 않았다.

## 리뷰 후 고친 것

commit 직후 리뷰에서 나온 지적을 반영했다. 인용 범위를 늘려 미리보기를 건너뛰는 조건까지 담았고, `/opt/node-tools`가 예시라는 점을 밝혔고, 용어를 "경로"와 "선언"으로 통일했다. README에는 Node와 npm이 필요하다는 점과 macOS에서만 확인했다는 점을 더했다.

## Consequences

- Playwright를 올리면 새 Chromium build가 필요할 수 있다. 그때는 README의 브라우저 설치 명령을 다시 실행한다.
- `bin/check-machine`은 이 설치를 검사하지 않는다. 같은 방식으로 선언한 ego-browser와 herdr session hook도 검사하지 않는다.
- Linux에서는 이 명령을 확인하지 않았다.
