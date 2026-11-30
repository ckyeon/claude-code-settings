# 0158 — test에 필요한 외부 의존물은 그 test를 돌리는 repo 안에 둔다

`user/shared/CLAUDE.md` 3절에 한 항목을 더했다. test에 필요한 다른 repo의 clone, venv, 도구의 data home은 그 test를 돌리는 repo 안에서 git이 무시하는 임시 폴더에 둔다. 그 경로와 다시 만드는 방법은 그 repo 문서에 적고, repo 밖에 만들어야 하면 먼저 사용자에게 묻는다.

## 경위

- 다른 프로젝트의 세션이 inbox에 남긴 건의(ADR 0098)에서 왔다. 한 세션이 plugin을 test하려고 다른 repo의 clone과 venv, 그리고 환경 변수로 지정한 도구의 data home(325M)을 test를 돌리는 repo 밖의 공용 작업 폴더에 만들었다.
- 보름 뒤 사용자가 그 폴더를 정리하다가 data home을 발견했지만, 무엇이고 어디서 왔는지 알 수 없었다. 출처는 세션 기록을 뒤져서야 찾았다. clone은 이미 지워져서 data home은 쓰는 곳이 없는 폴더로 남아 있었다.
- 같은 규칙이 한 프로젝트의 memory에 이미 있었다. 하지만 그 memory는 그 디렉터리에서 시작한 세션에만 보이고, 문제를 만든 세션은 다른 디렉터리에서 실행됐다.

## 결정

- **전역 `CLAUDE.md`에 둔다.** 어느 디렉터리에서 시작한 세션이든 이 규칙을 봐야 같은 일을 막는다.
- **"Tests only where asked" 바로 뒤에 둔다.** 둘 다 test를 다루는 항목이다.
- **다른 프로젝트의 도구 이름은 넣지 않는다.** data home은 그 도구의 환경 변수 이름 대신 "folders an env var points a tool at"으로 풀어 썼다.
