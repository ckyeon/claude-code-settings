# 상태

갱신: 2026-12-23

## 목표

- 새 기기나 cloud 세션에서 이 repo와 그 안의 문서만으로 같은 Claude Code 환경을 만든다.

## 지금 상태

- 2026-12-23에 이 기기에서 `bin/check-integrity`와 `bin/check-machine`에 오류가 없었다.
- cloud 세션에 닿는 설정은 아직 없다.
- 기본 모델은 Opus 5.6, effort는 `medium`이다. 이 모델의 eval에서 해롭다고 볼 설정은 나오지 않았다.
- `implicit-state-machines` skill은 초안이고 설치하지 않았다. 비교 시험은 끝났고 description 시험이 남았다.
- 알려진 버그: `uninstall.sh`는 백업이 디렉터리이면 복원하다 멈춘다.
- 알려진 버그: `bin/adopt --commit-now`는 파일을 쓴 뒤에 거부해서, 다시 실행하면 sidecar 항목이 중복된다.
- 알려진 버그: `bin/re-pin`에 같은 항목을 두 번 주면 두 번 기록한다.
- 알려진 버그: `bin/apply-template`은 복사 도중 실패하면 일부만 복사된 채 끝나는데, exit code는 아무것도 복사하지 않았을 때와 같은 1이다.

## 다음 할 일

- inbox 건의 1건의 처리가 남았다. `STATUS.md`의 조건부 할 일을 둘 곳에 관한 것이다.
- cloud 세션에 지시문을 넣는 방법을 정할 실험이 남았다. 확인할 것 네 가지는 ADR 0189에 있다.
- `implicit-state-machines`의 description 시험이 남았다. 절차는 이 기기의 `.eval-work/implicit-state-machines/NEXT.md`에 있다.
- 알려진 버그 네 개의 수정이 남았다.
- 다음 모델이 나오면: eval 채점 기준 두 개(`accurate`, `defines`)를 고칠지 정하는 일이 남았다. 이유는 ADR 0194에 있다.
- claude.ai 대화에서 한국어 규칙 없이 쓴 글의 품질 확인이 남았다. 이유는 ADR 0193에 있다.
- `code-review` skill이 파일 수십 개짜리 diff에서 파일을 건너뛰거나 줄 위치를 틀리면: open-code-review와의 비교 시험이 남았다. 방법은 ADR 0191에 있다.

## 정한 것

- cloud에는 지시문만 `~/.claude/CLAUDE.md` 하나로 합쳐 먼저 넣는다. cloud 세션이 읽는다고 문서에 적힌 사용자 파일이 이것뿐이다. ADR 0189
- eval은 평소 쓰는 effort인 `medium`으로 돌린다. 공식 문서가 권하는 시작점이기도 하다. ADR 0190

## 최근 끝낸 일

- 2026-12-23 Opus 5.6 eval 기준선을 남기고, 설정은 그대로 두기로 함 `371c3c7`
- 2026-12-23 claude.ai 개인 설정에서 한국어 규칙을 빼고, `STATUS.md` 절을 새 문구로 고침 `1678a79`
- 2026-12-23 이 repo의 상태를 `STATUS.md`에 두기로 함 `4775b3f`
- 2026-12-23 Opus 5.6의 effort를 정하고, eval이 실패한 실행을 채점하지 않게 고침 `7bac748`
- 2026-12-18 재현의 범위를 cloud 세션까지 넓힘 `b802c8c`
- 2026-12-18 한국어 규칙의 낱말 확인에 국립국어원 사전 API를 쓰고, 리뷰에서 나온 문제를 고침 `f8634df`

## 자세한 문서

- `README.md`: 설치 방법과 항목별 관리 수준.
- `docs/adr/`: 모든 결정 기록.
- `docs/research/`: 결정에 쓴 조사와 출처.
- `docs/PROVENANCE.md`: 외부에서 들인 항목의 출처 기록 방식.
- `evals/README.md`: eval 실행과 판정 방법.
