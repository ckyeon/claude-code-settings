# 0171 — 2026-12-08 설정 결정의 근거가 될 조사를 docs/research/에 둠

설정을 바꿀지 판단하려고 한 조사를 `docs/research/`에 Markdown 파일로 둔다. 첫 파일 `implicit-state-machines-prompt.md`는 널리 퍼진 "Find all of the implicit state machines in my app" 프롬프트의 출처, 이론적 근거, 효과 측정을 1차 자료로 확인하고, 앱 밖에도 쓸 수 있게 일반화한 프롬프트를 담는다. 이 프롬프트를 skill로 들일지는 아직 정하지 않았다. 정하게 되면 그 결정을 기록하는 ADR이 이 파일을 근거로 가리킨다. 파일은 공개 자료만 인용하므로 이 repo가 public이어도 문제가 없다.

## Considered Options

- LLM wiki에 두기: 사용자가 직접 읽고 고른 자료만 받는 저장소이고, 다른 프로젝트의 세션에서는 읽기만 한다.
- 조사를 남기지 않고 대화에서 결론만 쓰기: 나중에 skill로 들일지 정할 때 근거와 출처를 다시 찾아야 한다.
