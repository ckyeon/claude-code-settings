# 0223 — 2026-12-31 공개 문서에서 다른 프로젝트를 이름 대신 일반적인 말로 부른다

이 repo는 공개되어 있다. 문서에 나오는 다른 프로젝트와 조직을 "회사", "다른 비공개 repo", "그 프로젝트" 같은 말로 바꾸고, 그 안의 경로와 commit, branch, PR 번호, 식별자는 뺐다. 사용자가 정했다. 앞으로 쓰는 문서는 ADR 0222가 `CLAUDE.md`에 넣은 guardrail을 따른다.

- 고친 파일은 30개다. ADR 24개, `docs/migration-2026-08-31.md`, eval fixture, 규칙, script, sidecar, 사본 선언이다.
- 결정과 그 이유는 그대로 두었다. 세션 기록의 백업을 두는 곳만 "기기 밖"으로 넓혀 적었다(ADR 0026, ADR 0028).
- LLM wiki는 `user/shared/rules/knowledge-bases.md`가 이미 그 이름으로 부르므로 그 이름으로 적었다.
- 고칠 곳은 세 가지 방법으로 찾았다. 이름 목록으로 찾고, ADR과 직접 쓴 문서를 처음부터 끝까지 읽고, 다른 repo의 파일 이름과 견주었다. 고친 뒤에는 바꾼 낱말로 모든 파일을 다시 찾았다.

## Consequences

- git 이력을 다루는 방법은 ADR 0036과 같다.
- 기기를 옮긴 배경처럼 결정의 근거인 사실은 문서에 남는다.
- eval 과제 `claude-md-review-together`의 입력이 한 줄 바뀌었다. `evals/README.md`에 따라 이 과제의 다음 결과는 이전 결과와 직접 비교하지 않는다.
- `korean-writing.md`의 문구 하나가 바뀌어 `claude-ai/copies.json`도 같은 문구로 고쳤다. `korean-review`의 사본은 그 문구를 빼고 담으므로 claude.ai에 다시 올리지 않아도 된다.
