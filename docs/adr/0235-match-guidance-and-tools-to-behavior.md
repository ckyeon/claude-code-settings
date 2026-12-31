# 0235 — 2026-12-31 실제 동작과 어긋난 안내 둘과 도구 둘을 고친다

안내문이나 도구의 출력이 실제 동작과 달라서 Claude나 사용자가 잘못된 일을 하게 되는 네 곳을 고친다. 2026-12-31 리뷰에서 찾았다.

- **`/ask-matt` 안내**: 전역 `CLAUDE.md`는 어느 skill이 맞는지 모르면 `/ask-matt`를 실행하라고 했다. 이 skill에는 `disable-model-invocation: true`가 있다. [공식 문서](https://code.claude.com/docs/en/skills)에 따르면 사용자가 메시지에 `/ask-matt`를 적지 않았을 때 Claude가 이 skill을 부르면 Claude Code가 막는다. 그래서 사용자에게 권하라는 문장으로 바꿨다. ADR 0043이 이 줄을 넣은 뜻은 그대로다.
- **plugin 설치 안내**: `install.sh`는 template에서만 켜는 plugin도 `/plugin install` 줄로 출력하고, 그 뒤에 project scope 전용이라는 주석을 붙였다. [공식 문서](https://code.claude.com/docs/en/plugins/install)에 따르면 Claude Code 2.1.339부터 이 명령은 묻지 않고 user scope에 설치한다. README의 3단계대로 실행하면 그 plugin이 모든 프로젝트에서 켜지고, 모든 기기가 함께 쓰는 `user/shared/settings.json`에 적힌다. 그러면 `clangd-lsp`를 user scope에서 뺀 ADR 0062의 결정이 뒤집힌다. 이제 이런 plugin은 따로 모아서, 프로젝트 폴더에서 실행할 `claude plugin install <plugin>@<marketplace> --scope project` 명령으로 출력한다. 같은 줄에 주석으로 표시하던 ADR 0007의 방식은 여기서 끝난다. `clangd-lsp`의 README도 세션에서 `/plugin install`을 실행하고 project scope를 고르라고 적고 있어서 함께 고쳤다.
- **`bin/check-integrity`의 줄 번호**: skill 본문에서 찾은 오류와 경고의 줄 번호가 frontmatter의 줄 수만큼 작게 나왔다. Stop hook은 이 출력을 Claude에게 넘기며 적힌 줄을 고치라고 한다. 이제 파일의 첫 줄부터 센다.
- **`bin/sources-index`의 인수**: 인수를 무시해서 `--help`를 줘도 `SOURCES.md`를 다시 썼다. 이제 `--help`는 사용법을 출력하고, 모르는 인수를 주면 오류를 내고 exit code 2로 끝난다. 두 경우 모두 파일을 쓰지 않는다.

## Considered Options

- **README의 3단계만 고치기**: 한 줄로 끝난다. 그러나 `install.sh`는 계속 그 줄을 실행하라고 출력하고, 그 명령은 어디에서 실행해도 주석이 말하는 project scope에 설치하지 않는다.

## Consequences

- user scope에서 켜는 plugin이 없으면 `install.sh`는 `/plugin` 줄을 출력하지 않는다. 그래서 README의 3단계에 "if any"를 넣었다.
- template에서만 켜는 plugin이 third-party marketplace에 있으면 marketplace를 등록하는 명령도 `--scope project`를 붙여 함께 출력한다. 선언한 plugin의 marketplace를 user scope에 둔다는 ADR 0095의 규칙은 이런 plugin에는 더 적용하지 않는다. settings에 적혀 있기만 하고 기기에 등록되지 않은 marketplace에서는 `claude plugin install`이 실패하는 것을 임시 `HOME`에서 확인했다.
- 전역 `CLAUDE.md`는 cloud 세션에도 복사되지만 skill은 복사되지 않는다(ADR 0196). cloud 세션의 Claude는 그곳에 없는 `/ask-matt`를 권할 수 있다.
