# 상태

갱신: 2026-12-31

## 목표

- 새 기기나 cloud 세션에서 이 repo와 그 안의 문서만으로 같은 Claude Code 환경을 만든다.

## 지금 상태

- 2026-12-23에 이 기기에서 `bin/check-integrity`와 `bin/check-machine`에 오류가 없었다.
- cloud environment의 setup script가 전역 지시문을 cloud 세션에 넣는다. 2026-12-23에 Project의 cloud thread가 세 파일을 모두 읽는 것을 확인했다. 이 environment를 고르지 않은 세션과 Project에는 닿지 않고, 한 번 시험했을 때 Project의 coordinator에도 닿지 않았다.
- 전역 규칙 `adr.md`가 모든 프로젝트에 Nygard 방식의 ADR을 쓰게 한다. 2026-12-31에 임시 repo 네 개에서 의도대로 동작했다. push하지 않아 cloud 세션에는 아직 닿지 않는다.
- 기본 모델은 Opus 5.6, effort는 `medium`이다. 이 모델의 eval에서 해롭다고 볼 설정은 나오지 않았다.

## 다음 할 일

- 다음 모델이 나오면: eval 채점 기준 두 개(`accurate`, `defines`)를 고칠지 정하는 일이 남았다. 이유는 ADR 0194에 있다.
- claude.ai 대화에서 한국어 규칙 없이 쓴 글의 품질 확인이 남았다. 이유는 ADR 0193에 있다.
- `code-review` skill이 파일 수십 개짜리 diff에서 파일을 건너뛰거나 줄 위치를 틀리면: open-code-review와의 비교 시험이 남았다. 방법은 ADR 0191에 있다.

## 정한 것

- cloud에는 전역 `CLAUDE.md`와 rule 세 개만 원본 그대로 복사한다. skill, hook, plugin은 필요해질 때 정한다. ADR 0196, ADR 0213
- eval은 평소 쓰는 effort인 `medium`으로 돌린다. 공식 문서가 권하는 시작점이기도 하다. ADR 0190

## 최근 끝낸 일

- 2026-12-31 모든 프로젝트에 적용하는 ADR 규칙을 더함 `84f5e4f`
- 2026-12-24 README를 나눈 변경을 리뷰해 찾은 문제를 고침 `e832274`
- 2026-12-24 `install.sh`가 기기별 설정 문서를 안내하고, template 복사 규칙을 `--help`로 옮김 `949cd81`
- 2026-12-24 README를 줄이고 관리 범위와 기기별 설정을 `docs/`로 옮김 `caf9fb4`
- 2026-12-24 video template의 `auto-editor` skill 5개의 pin을 옮겨 upstream 변경 검토를 마침 `8a2ab55`
- 2026-12-24 Phaser template의 skill 28개를 4.3.0에 맞추고 새 skill 5개를 들임 `867be17`
- 2026-12-24 Next.js template skill 17개의 pin을 옮김 `ac0c932`
- 2026-12-24 전역 MCP server 4개와 plugin 8개의 pin을 옮김 `ea1fe2f`
- 2026-12-24 `mattpocock/skills`에서 들인 27개를 새 commit으로 옮김 `47fe7fb`
- 2026-12-24 user scope skill의 참고 파일을 묻지 않고 읽게 허용함 `fe79806`

## 자세한 문서

- `README.md`: 설치, 설정 변경, template 사용 방법.
- `docs/scope.md`: 항목별 관리 수준과 범위 밖 목록.
- `docs/machine-setup.md`: 기기마다 따로 하는 설정.
- `cloud/README.md`: cloud 세션에 지시문을 넣는 순서.
- `docs/adr/`: 모든 결정 기록.
- `docs/research/`: 결정에 쓴 조사와 출처.
- `docs/PROVENANCE.md`: 외부에서 들인 항목의 출처 기록 방식.
- `evals/README.md`: eval 실행과 판정 방법.
