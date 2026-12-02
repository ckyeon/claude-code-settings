# 0165 — 2026-12-02 check-updates의 82건을 re-pin하고 next.js skill 2개를 들이며 ADR을 지우지 않는다고 적음

`check-updates --deep`에서 outdated로 나온 12개 source의 항목 82건을 모두 옮겼다. ADR 0145가 auto-editor 31.10.0까지 보류한 `auto-editor-transcribe`도 이 기기의 auto-editor가 31.11.0이라 함께 옮겼다. Next.js template에는 `next-performance`와, ADR 0069가 미룬 뒤 결정하지 않은 `next-bundle-optimizer`를 들였다. 새 `domain-modeling`이 옛 ADR을 지우라고 하므로 이 repo `CLAUDE.md`에 ADR을 지우지 않는다는 문장을 더했다.

## 바뀐 내용 (`copied` 18건)

- **`auto-editor-transcribe`** (`ed80cb27`): `-l`이 `eng`, `en-US` 같은 code와 `english` 같은 이름을 받고, 모르는 언어는 error로 처리한다고 안내한다. 예시에서 `--format srt`가 빠졌는데, `-o`의 확장자로 format을 정하므로 동작은 같다.
- **mattpocock/skills 4건** (`fe3b143d`)
  - `domain-modeling`: `ADR-FORMAT.md`에 "When a decision changes" 절이 생겼다. 코드가 ADR과 달라지면 새 ADR을 쓰고 옛 ADR은 지우라고 한다. Status frontmatter 항목은 빠졌다. `GLOSSARY-FORMAT.md`는 정의 안의 다른 용어를 굵게 쓰라고 한다. 아래 "ADR 삭제 지시"를 본다.
  - `implement`: 작업을 먼저 commit하고 그다음 code-review를 부른다. 리뷰에서 나온 수정은 그 위에 commit한다.
  - `setup-matt-pocock-skills`: `issue-tracker-github.md`의 wayfinder frontier 조회가 `gh api .../sub_issues`를 jq로 거르는 명령이 되었다.
  - `to-tickets`: issue template의 `## Parent`가 `## Parent (optional)`이 되었다.
- **phaser 7건** (`0b1f27c2`): 항목마다 docs commit이 하나씩 있고, 모두 v4.2.1 동작과 어긋난 설명을 고쳤다. `animations`의 per-frame duration, `cameras`의 `addGlow` 인자 순서와 `fx.colorMatrix.grayscale()`, `events-system`의 SHUTDOWN 정리 handler, `game-setup-and-config`의 v3 시절 항목, `groups-and-containers`의 Container depth 정렬과 Layer mixin, `scale-and-responsive`의 pixel-art recipe, `time-and-timers`의 TimerEvent 재사용이다. Layer 설명은 4.1 이상을 전제한다.
- **next.js template skill 5건** (`bdd0d4f1`)
  - bundled docs 경로가 웹사이트와 같은 모양(`dist/docs/app/...`, `dist/docs/messages/<slug>.md`)으로 바뀌었다. 이 경로는 v16.5.0-canary.77 이상에만 있어서, stable 16.4.6에서는 첫 경로가 실패하고 skill 안의 대안 경로로 넘어간다.
  - navigation 확인에 Navigation Inspector나 Playwright `instant()`를 쓴다.
  - 두 optimizer는 반복 작업을 dev server의 `instant()`로 하고, 실패 기준선과 최종 확인만 production build에서 하도록 규칙을 완화했다.
- **agent-browser `core`** (v0.45.0): `--engine firefox`로 Firefox 150 이상을 WebDriver BiDi로 띄우고, Firefox에서 거부되는 flag 목록이 붙었다. `frame`으로 iframe을 고르면 `eval`과 element 명령이 그 안에서 실행되고, snapshot은 중첩 iframe을 4단계까지 펼친다. CLI가 v0.44.x 이하면 새 iframe 안내가 맞지 않는다. template은 CLI 버전을 고정하지 않는다.

`/name` 참조와 Skill tool 호출 문구는 새로 생기거나 사라진 것이 없다.

## pin만 옮긴 항목 (64건)

- `inspired-by` 5건. 등록 명령과 설치 명령은 모두 그대로다.
  - `fetch` 2026.11.27: GHSA-g7v6-hfx3-8rv6을 고쳤다. backslash나 `;` path parameter를 쓴 경로가 robots.txt의 `Disallow`를 통과하던 문제다. 이 기기의 uv cache는 이미 이 버전이다.
  - `github`: v2.3.0 뒤의 release되지 않은 commit이다. 새 tool `list_code_quality_findings`와 `enable_pull_request_auto_merge`는 기본으로 꺼진 toolset과 feature flag 뒤에 있어서 README의 등록으로는 보이지 않는다.
  - `context7` 4.9.2: 호스팅 server가 teamspace에 설치된 skill을 MCP skills extension으로 내준다(beta). tool, URL, header는 그대로다. 검토한 뒤 upstream HEAD에 docs commit 하나가 더해져서 pin은 `41dfa8dd`다.
  - `remotion` 4.0.548: skill은 14개 그대로다. `remotion-best-practices`에 Studio 배포 절이, `remotion-captions`에 `remotion whisper transcribe` CLI가 더해졌다.
  - `sequential-thinking`: MCP Registry용 `server.json`과 test만 바뀌었다.
- 내용 변경이 없는 59건: mattpocock/skills 23건, phaser 21건, claude-plugins-official plugin 7건, auto-editor 4건, agent-browser 3건(`dogfood`, `modern-web-guidance`, `vercel`), herdr-core 1건이다.

## `to-tickets`

ADR 0100의 local 수정(step 4b) 때문에 `bin/re-pin`이 이 항목에서 멈춘다. `docs/PROVENANCE.md` Edge cases의 절차대로 `--overwrite-local`과 `--notes`로 옮긴 다음, 덮어쓰기 전 파일에서 step 4b를 같은 자리에 다시 넣었다. SKILL.md에 남은 차이는 upstream의 Parent 절 변경뿐이다.

## ADR 삭제 지시

새 `domain-modeling`은 "delete the old ADR. Git keeps it."이라고 적는다. 이 repo는 변경마다 ADR을 남겨 결정 이력을 빠짐없이 두고, 이 skill은 ADR을 쓸 때마다 trigger된다. 이 repo `CLAUDE.md`의 "Record a decision"에, 코드가 지나간 ADR도 지우지 않고 바뀐 결정은 새 ADR에 대신하는 옛 ADR의 번호를 적는다는 문장을 더했다. 다른 프로젝트는 upstream 방식을 따른다.

### Considered Options

- skill에서 그 문장을 빼는 local 수정: re-pin할 때마다 손으로 합쳐야 해서 택하지 않았다.
- user-scope rule에 같은 문장을 넣어 모든 프로젝트에서 ADR을 남기기: 다른 프로젝트에서는 ADR 이력을 어떻게 둘지 사용자가 정한 적이 없다.
- `domain-modeling`만 옛 pin에 남기기: 같은 구간의 glossary 규칙도 함께 못 받는다.

## video template

`project-templates/video/CLAUDE.md`의 `--cut` 제약 설명은 31.6.0 기준이었다(ADR 0145 후속). 31.10.0의 "Let range options take several ranges"(`5fc1498`)가 이 제약을 풀었다. 이 기기의 31.11.0에서 20초 test 영상에 `--cut 0,30 -10sec,end`를 주어 9초가 남는 것을 확인했다. 그 줄을, auto-editor skill들이 31.10.0 이상을 전제하며 그보다 낮으면 `brew upgrade auto-editor`를 실행하라는 안내로 바꿨다.

## 새 항목

- **`next-bundle-optimizer`** (들임): client bundle 크기, 중복 dependency, 상호작용 때까지 미룰 수 있는 기능 같은 browser 초기 로딩 작업을 감사하고 줄인다. 기본은 audit mode다. ADR 0069가 "다음 점검에서 다시 본다"로 미룬 뒤 결정한 ADR이 없었고, pin이 생성일을 지나 `--deep`의 NEW 보고에서도 빠져 있었다. 넘기는 대상인 `next-cache-components-optimizer`, `next-partial-prefetching-optimizer`, `next-dev-loop`은 모두 들어와 있다.
- **`next-performance`** (들임, 2026-12-01 생성): 느린 Next.js 앱의 원인이 server 요청인지 browser인지 가려 진단한다. server 쪽은 `next experimental-request-insights`를 쓰고 browser 쪽은 `next-bundle-optimizer`를 audit mode로 부른다. 이 위임은 `` `next-bundle-optimizer` in audit mode `` 형태라서 `bin/check-integrity`가 검사하지 않으므로, 두 skill을 함께 들였다.
- template `CLAUDE.md`의 skill 주제 목록에 느린 앱 진단과 browser bundle 크기를 더했다.
- 들이지 않은 것: mattpocock/skills의 `skills/in-progress/perfect-docs`. 라이브러리 문서 사이트의 구조와 CI 검사를 정의한다. upstream이 "Beta"라고 부르는 bucket에 있고, 지금 들인 skill들이 다루지 않는 범위다.

## 후속

- `bin/check-updates --deep`은 clone이 일시적인 오류(`expected 'packfile'`)로 실패해도 다시 시도하지 않는다. 이번에는 claude-plugins-official의 7건이 error로 나와 그 source만 손으로 다시 돌렸다.
- 미뤄 둔 NEW 항목은 pin이 그 생성일을 지나면 `--deep` 보고에서 사라진다. `next-bundle-optimizer`가 이렇게 두 달 가까이 빠져 있었다.
- `bin/check-integrity`는 `` `name` in audit mode ``처럼 "skill"이라는 낱말 없이 backtick으로만 쓴 위임을 검사하지 않는다.
