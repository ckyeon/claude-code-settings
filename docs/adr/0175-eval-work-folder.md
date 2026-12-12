# 0175 — 2026-12-13 skill 초안과 eval 작업 파일을 gitignore한 .eval-work/에 둠

`implicit-state-machines` skill을 평가하는 동안 초안, fixture, 실행 결과, 채점, viewer를 세션 scratchpad에 두었다. 며칠 뒤 시스템의 임시 파일 정리가 scratchpad의 파일을 모두 지웠다. ADR 0120의 eval 작업 디렉터리도 같은 이유로 남지 않았다. 초안을 `user/shared/skills`에 두면 지워지지는 않지만, symlink를 거쳐 바로 live가 된다. 그러면 skill이 없는 기준선 실행에도 보이고, description이 걸리는지 재는 시험에서도 진짜 skill이 시험용 command와 함께 떠서 측정이 흐려진다.

그래서 repo 안에 gitignore한 `.eval-work/`를 두고 skill 초안과 eval 작업 파일을 거기에 둔다. 전역 CLAUDE.md는 시험이 쓰는 외부 파일을 그 repo의 gitignore한 임시 폴더에 두고, 경로와 다시 만드는 법을 repo 문서에 적으라고 한다. 그래서 CLAUDE.md의 "Repo at a glance"와 README의 Scope 목록에 적었다. 이 폴더는 machine-local이고, 기기를 재현하는 데 필요하지 않다.

## Considered Options

- repo 밖 홈 디렉터리 아래에 두기: 전역 CLAUDE.md가 repo 밖에 만들 때는 먼저 물으라고 하고, 다른 세션이 위치를 찾기 어렵다.
- `evals/`에 두기: `evals/`는 user-scope 설정 전체를 `run.py`로 재는 commit된 도구다. skill 하나의 초안과 일회성 작업 파일은 성격이 다르다.
