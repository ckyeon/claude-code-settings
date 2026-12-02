# 0166 — 2026-12-02 domain-modeling이 옛 ADR을 지우라고 해도 이 repo의 ADR은 지우지 않음

ADR 0165에서 re-pin한 `domain-modeling`은 코드가 더는 따르지 않는 ADR을 지우라고 한다. 이 repo는 ADR을 하나도 지우지 않는다. 결정이 바뀌면 새 ADR을 쓰고, 그 ADR이 대신하는 옛 ADR의 번호를 새 ADR에 적는다. 이 규칙을 `CLAUDE.md`의 "Record a decision"에 더했다.

## 배경

upstream `ADR-FORMAT.md`에 새로 생긴 "When a decision changes" 절은 이렇게 적는다.

> When the code moves on from an ADR, write a new ADR for the new decision, list the old approach in its Considered Options ("we did this, and dropped it, because..."), and delete the old ADR. Git keeps it. Also delete any ADR that fails the bar below.

이 repo는 변경마다 ADR을 남겨 결정 이력을 빠짐없이 둔다. `domain-modeling`은 ADR을 쓰거나 고칠 때 trigger되므로, 이 repo의 session에서 Claude가 이 skill을 따라 옛 ADR을 지울 수 있었다. 다른 프로젝트는 upstream 방식을 그대로 따른다.

## Considered Options

- skill에서 그 문장을 빼는 local 수정: re-pin할 때마다 손으로 합쳐야 해서 택하지 않았다.
- user-scope rule에 같은 문장을 넣어 모든 프로젝트에서 ADR을 남기기: 다른 프로젝트에서는 ADR 이력을 어떻게 둘지 사용자가 정한 적이 없다.
- `domain-modeling`만 옛 pin에 남기기: 같은 구간의 glossary 규칙도 함께 받지 못한다.

## 경과

처음에는 ADR 0165에 함께 적었다. 리뷰에서 re-pin과 성격이 다른 결정이라 따로 두어야 찾기 쉽다는 지적을 받고 이 ADR로 옮겼다.
