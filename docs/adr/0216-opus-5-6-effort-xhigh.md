# 0216 — 2026-12-31 Opus 5.6의 effort를 xhigh로 바꾼다

ADR 0190은 `modelSettings`의 `claude-opus-5-6`을 `medium`으로 적었다. 그 뒤 사용자가 `/effort`에서 `xhigh`를 기본값으로 저장해 썼고, 이 값으로 확정했다. ADR 0190의 effort 결정만 바꾼다. 같은 ADR이 정한 eval runner의 동작은 그대로다.

`medium`은 Opus 5.5와 그 뒤 모델의 기본값이다. [model configuration 문서](https://code.claude.com/docs/en/model-config#choose-an-effort-level)는 `medium`을 범위가 분명한 일상 작업에, `high`를 검증이 중요하거나 예외 상황이 많은 작업에 권한다. `xhigh`는 "Deeper reasoning at higher token spend"라고만 적는다. 2026-12-31에 확인했다.

같은 파일에 commit하지 않고 남아 있던 `model` 변경도 함께 넣는다. `/model`에서 다시 고른 값이라, ADR 0052가 정한 `opus[1m]`이 `opus`로 바뀌었다. 같은 문서에 따르면 `opus`가 Opus 4.7이나 그 뒤 모델을 가리킬 때 `[1m]`은 효과가 없으므로 동작은 같다.

## Consequences

- 같은 작업에 token을 더 쓴다.
- eval은 평소 쓰는 effort로 돌리므로 다음 모델은 `xhigh`로 잰다. Opus 5.6의 기준선(ADR 0194)은 `medium`에서 잰 것이라, 둘을 비교하면 모델의 차이와 effort의 차이가 섞인다. 지금 다시 재지는 않는다.
