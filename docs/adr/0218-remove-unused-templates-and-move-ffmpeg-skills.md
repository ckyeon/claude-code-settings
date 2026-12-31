# 0218 — 2026-12-31 쓰지 않는 template 세 개를 지우고, ffmpeg용 skill 둘을 user scope로 옮긴다

project template `phaser`, `video`, `rust`를 지운다. 들인 뒤 시험 말고는 적용한 기록이 없고, 사용자에게 이 종류의 새 프로젝트를 만들 계획이 없다. 이 template만 쓰던 plugin 선언 `hyperframes`, `remotion`, `rust-analyzer-lsp`와 user settings의 `remotion` marketplace도 함께 지운다. ADR 0058, 0059, 0111, 0112, 0208, 0209가 정한 것이 여기서 끝난다.

## video template에 있던 skill 7개

- `ffmpeg-recipes`와 `edit-by-transcript`는 `user/shared/skills/`로 옮긴다. 최근 두 달 동안 ffmpeg 명령은 이 template을 쓰지 않은 폴더 10곳에서 242번 나왔다. template은 프로젝트마다 하나만 고를 수 있어서, 다른 종류의 프로젝트에서는 이 skill들을 쓸 수 없었다. 써 보고 불리지 않으면 지운다.
- `auto-editor` skill 5개는 지운다. 부른 기록이 없다. `auto-editor` 명령은 옮긴 두 skill이 계속 쓰고, 옵션은 `--help`에 있다.

template의 `CLAUDE.md`에 있던 설치 방법은 `ffmpeg-recipes`의 `references/setup.md`로 옮기고 `docs/machine-setup.md`에서 가리킨다. 두 skill 안의 경로는 `~/.claude/skills/`로 바꿨다. HyperFrames와 Remotion은 plugin이 아니라 npm package로 안내한다.

## Considered Options

- **template을 남기고 skill만 지우기**: `CLAUDE.md`와 `settings.json`만 남기면 비용은 거의 없다. 쓸 계획이 없으므로 종류를 고르는 표와 목록에 남겨 둘 이유도 없다.
- **`phaser`의 skill을 남기기**: skill 33개는 phaser npm package의 `node_modules/phaser/skills`에 같은 파일이 있다. Phaser 프로젝트를 만들면 설치한 버전에 맞는 것을 거기서 읽는다.

## Consequences

- Phaser와 Remotion 프로젝트는 `package.json`이 있으므로 이제 `nodejs` template을 제안받는다. Rust 프로젝트에는 제안하지 않는다.
- user scope의 skill description이 두 개 늘어 모든 세션의 context에 들어간다.
- `track`이 `marketplace`인 항목이 없어졌다. `bin/check-updates`의 그 기능은 남겨 둔다.
- `apply-project-template`의 `HYPERFRAMES_SKIP_SKILLS=1` 안내는 남긴다. 다른 종류의 프로젝트에서도 HyperFrames를 쓸 수 있고, 이 변수가 없으면 HyperFrames가 이 repo의 `user/shared/skills`에 skill을 설치한다.
