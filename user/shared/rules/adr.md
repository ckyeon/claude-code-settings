# ADR

**적용:** git repo에서 아래 기준에 드는 결정을 하거나 기존 ADR과 관련된 코드나 설정을 바꿀 때 이 규칙을 따른다. 이 규칙이 프로젝트의 CLAUDE.md와 다르면 CLAUDE.md를 따르고, 이미 `docs/decisions.md`를 쓰는 프로젝트는 그 파일을 계속 쓴다. ADR의 기준, 형식, 바뀐 결정을 처리하는 방법이 `domain-modeling` skill과 다르면 이 규칙을 따른다.

ADR(Architecture Decision Record)은 결정 하나와 그 이유를 적는 짧은 문서다. 나중에 온 사람이 이유를 모른 채 결정을 그대로 따르거나 뒤집는 일을 막으려고 쓴다. 기준과 형식은 Michael Nygard의 방식을 따른다.

## 기준

구조, 비기능 특성(성능, 보안, 가용성 등), 의존성, 인터페이스, 구축 기법(construction techniques)에 영향을 주는 결정 가운데 프로젝트의 나머지 진행에도 영향을 주는 것을 적는다. 나중에 할 큰 변경처럼 아직 코드에 반영하지 않은 결정도 적는다. 여기에 들지 않는 버그 수정, 이름 변경, 문구 수정은 적지 않는다.

## 쓰고 읽는 때

- 사용자가 정한 결정은 Status를 "Accepted"로 적는다.
- Claude가 고른 결정은 Status를 "Proposed"로 적고 사용자에게 알린다. 사용자가 동의하면 Status를 "Accepted"로 바꾼다.
- ADR은 결정했을 때 쓴다. 그 결정을 반영한 변경이 있으면 같은 commit에 넣고, 없으면 ADR만 따로 넣는다.
- 기존 ADR과 관련된 코드나 설정을 바꾸기 전에 그 ADR을 읽는다. 하려는 변경이 ADR과 어긋나거나 ADR의 Context가 지금 상황과 다르면 먼저 사용자에게 말한다.

## 형식

ADR은 `docs/adr/NNNN-slug.md`에 쓴다. 번호는 가장 큰 번호에 1을 더해 정하고, 한 번 쓴 번호는 다시 쓰지 않는다. 절의 이름과 순서는 아래 그대로 둔다.

```markdown
# ADR NNNN: 짧은 명사구로 쓴 제목

## Context

결정에 영향을 준 기술적, 정치적, 사회적 사정과 이 프로젝트만의 사정을 평가 없이 사실로 적는다. 서로 부딪치는 사정은 부딪친다고 밝힌다. 앞선 ADR의 Consequences가 이번 결정의 사정이 되면 그 ADR의 번호를 적는다.

## Decision

위 사정에 어떻게 대응하기로 했는지를 "우리는 ~한다"처럼 능동형의 완결된 문장으로 적는다. 대안을 검토했으면 고르지 않은 이유도 적는다.

## Status

Proposed, Accepted, "Superseded by ADR NNNN" 중 하나.

## Consequences

결정을 적용한 뒤의 상황을 적는다. 좋은 결과, 나쁜 결과, 어느 쪽도 아닌 결과를 모두 적는다.
```

나중에 이 프로젝트를 맡을 개발자와 대화하듯, 완결된 문장을 문단으로 묶어 쓴다. 글머리 목록은 보기 좋게 나눌 때만 쓰고, 항목도 완결된 문장으로 쓴다. 전체 길이는 한두 쪽으로 한다.

## 결정이 바뀌면

옛 ADR을 지우지 않는다. 새 ADR을 쓰고, 그 ADR이 Accepted가 되면 옛 ADR의 Status만 "Superseded by ADR NNNN"으로 바꾼다. 옛 ADR에 Status가 없으면 그 절을 더한다.
