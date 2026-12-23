# 0211 — `install.sh`가 `docs/machine-setup.md`를 안내하고, template 복사 규칙은 `apply-template --help`에 둔다

ADR 0210으로 기기별 설정이 `docs/machine-setup.md`에 모였지만 `install.sh`의 마지막 안내에는 이 문서가 없어서 한 줄을 더했다. `apply-project-template` skill은 복사 규칙의 정본이 `--help`라고 적었는데 `--help`에는 종료 코드만 있고 복사 규칙이 없었다. 규칙을 `--help`에 넣고 README는 그 명령을 가리키게 했다.
