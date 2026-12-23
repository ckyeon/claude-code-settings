# 0204 — 2026-12-24 user scope skill의 파일 읽기를 허용한다

기본 권한의 `claude -p`를 다른 프로젝트에서 실행하면 Claude가 user scope skill의 참고 파일을 읽지 못하고 `SKILL.md`만으로 진행했다(ADR 0203). `user/shared/settings.json`에 읽기 허용 규칙 두 개를 넣는다. [공식 문서](https://code.claude.com/docs/en/permissions#symlinks)에 따르면 symlink를 거친 읽기는 요청한 경로와 실제 경로가 모두 허용 규칙에 맞아야 하므로, `~/.claude/skills`와 그 symlink가 가리키는 이 repo의 폴더를 함께 적는다.

## Considered Options

- **`Read(//**/claude-code-settings/user/shared/skills/**)`(선택)**: repo를 어디에 clone해도 폴더 이름이 같으면 맞는다.
- **`Read(~/infra/claude-code-settings/...)`**: 범위는 더 좁지만 repo를 다른 곳에 둔 기기에서는 맞지 않는다.

## Consequences

- repo를 다른 이름으로 clone한 기기에서는 둘째 규칙이 맞지 않아 전처럼 막힌다.
- gitignore된 `synced/`와 `.trash/`도 묻지 않고 읽는다. skill 폴더에 비밀 값을 두지 않는다.
- `ego-browser`는 이 repo 밖을 가리키는 symlink라서 그 참고 파일은 전처럼 막힌다. 사용법은 대부분 `ego-browser skill` 명령이 알려 주므로 규칙을 더하지 않는다.
- 읽기만 허용한다. skill 파일을 고치는 권한은 그대로다.
