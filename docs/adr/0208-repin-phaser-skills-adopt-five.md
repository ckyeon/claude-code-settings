# 0208 — 2026-12-24 Phaser template의 skill 28개를 4.3.0에 맞추고 새 skill 5개를 들인다

`bin/check-updates --deep`이 찾은 변경을 검토하고 `project-templates/phaser/`의 skill 28개를 `phaserjs/phaser` `f23171b8`로 옮긴다. upstream이 28개를 모두 Phaser 4.3.0에 맞춰 다시 썼고, 옛 skill이 틀리게 적은 API 설명을 바로잡았다. 옛 pin과 다른 로컬 수정은 없었다. commit 설명과 일부 파일을 읽었고 diff 전체를 읽지는 않았다.

새로 생긴 `phaser4-core`, `lighting`, `masks-and-stencils`, `custom-rendering`, `world3d`도 들인다. 개정된 기존 skill들이 이 5개를 가리킨다.

template의 `CLAUDE.md`는 skill이 저절로 불린다는 말 대신, Phaser 작업 전에 `phaser4-core`를 읽고 그 표가 가리키는 skill을 읽으라고 적는다. description 합계가 28개의 7,621자에서 33개의 28,198자로 늘었기 때문이다. 공식 문서(code.claude.com/docs/en/skills)에 따르면 skill 목록은 context window의 1%까지만 쓰고, 넘으면 적게 부른 skill의 description부터 뺀다. 이름은 남는다.

## Considered Options

- **`skillListingBudgetFraction`으로 한도를 늘린다**: 그 설정을 쓰는 모든 세션이 context를 더 쓰므로 고르지 않았다.
- **새 skill을 들이지 않는다**: 기존 skill의 링크가 없는 파일을 가리키게 되므로 고르지 않았다.
