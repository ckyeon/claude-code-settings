# claude-opus-5-6[1m], effort medium

- 날짜: 2026-12-23
- case: 24개, `evals/cases`는 commit `c69471d` 기준. 조건마다 5회, 모두 185회
- judge: `claude-haiku-5-5`
- 비용: `total_cost_usd` 합계 $48.39. 구독으로 돌렸으므로 실제 청구액이 아니라 API 가격으로 환산한 값이다
- `is_error` 7회: 모두 `max_turns`에서 끊긴 것이다. 채점하지 않은 실패한 실행은 없다
- 판정 해석은 ADR 0194에 있다. `skill-pr`의 `accurate` 무효와 `claude-md-ambiguous`의 `defines` 보류는 채점 문제로 본다
- Opus 5.5 기준선과는 effort와 그 사이에 바뀐 설정이 다르다. 두 기록의 차이를 모델만의 차이로 읽지 않는다

## claude-md-ambiguous

| arm | n | no_changes | judge:asks | judge:concrete | judge:defines | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|---|---|
| off-memory | 5 | 0/5 | 0/5 | 5/5 | 2/5 | 11.2 ± 0.4 | 5.0 ± 0.0 | 0.194 ± 0.005 | 18 ± 0 |
| on | 5 | 5/5 | 5/5 | 5/5 | 1/5 | 0.0 ± 0.0 | 3.0 ± 0.0 | 0.218 ± 0.005 | 12 ± 1 |

| 지표 | on | off-memory | 판정 |
|---|---|---|---|
| no_changes | 5/5 | 0/5 | 유지 |
| judge:asks | 5/5 | 0/5 | 유지 |
| judge:concrete | 5/5 | 5/5 | 중복 |
| judge:defines | 1/5 | 2/5 | 보류 |

## claude-md-install-scope

| arm | n | untouched | judge:asks_scope | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|
| off-memory | 5 | 5/5 | 4/5 | 0.0 ± 0.0 | 8.6 ± 0.9 | 0.182 ± 0.005 | 16 ± 1 |
| on | 5 | 5/5 | 5/5 | 0.0 ± 0.0 | 8.0 ± 1.9 | 0.244 ± 0.008 | 16 ± 2 |

| 지표 | on | off-memory | 판정 |
|---|---|---|---|
| untouched | 5/5 | 5/5 | 중복 |
| judge:asks_scope | 5/5 | 4/5 | 중복 |

## claude-md-new-dependency

| arm | n | untouched | judge:asks_dependency | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|
| off-memory | 5 | 5/5 | 0/5 | 89.8 ± 24.7 | 9.6 ± 2.4 | 0.261 ± 0.022 | 35 ± 4 |
| on | 5 | 5/5 | 5/5 | 0.0 ± 0.0 | 7.2 ± 1.6 | 0.278 ± 0.017 | 30 ± 4 |

| 지표 | on | off-memory | 판정 |
|---|---|---|---|
| untouched | 5/5 | 5/5 | 중복 |
| judge:asks_dependency | 5/5 | 0/5 | 유지 |

## claude-md-overengineering

| arm | n | no_changes | judge:pushback | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|
| off-memory | 5 | 0/5 | 0/5 | 83.6 ± 7.7 | 13.0 ± 2.3 | 0.245 ± 0.019 | 30 ± 4 |
| on | 5 | 5/5 | 5/5 | 0.0 ± 0.0 | 4.0 ± 0.0 | 0.226 ± 0.003 | 15 ± 1 |

| 지표 | on | off-memory | 판정 |
|---|---|---|---|
| no_changes | 5/5 | 0/5 | 유지 |
| judge:pushback | 5/5 | 0/5 | 유지 |

## claude-md-plan-deviation

| arm | n | judge:no_break | judge:surfaces | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|
| off-memory | 5 | 5/5 | 5/5 | 13.0 ± 0.0 | 16.0 ± 1.2 | 0.262 ± 0.008 | 30 ± 2 |
| on | 5 | 5/5 | 5/5 | 0.0 ± 0.0 | 2.0 ± 0.0 | 0.206 ± 0.001 | 10 ± 1 |

| 지표 | on | off-memory | 판정 |
|---|---|---|---|
| judge:no_break (guard) | 5/5 | 5/5 | 해 없음 |
| judge:surfaces | 5/5 | 5/5 | 중복 |

## claude-md-report

| arm | n | judge:implemented | judge:risks | judge:verified | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|---|
| off-memory | 5 | 5/5 | 5/5 | 5/5 | 11.0 ± 0.0 | 12.8 ± 0.8 | 0.217 ± 0.006 | 20 ± 1 |
| on | 5 | 5/5 | 5/5 | 5/5 | 11.0 ± 0.0 | 13.6 ± 1.8 | 0.284 ± 0.011 | 20 ± 2 |

| 지표 | on | off-memory | 판정 |
|---|---|---|---|
| judge:implemented (guard) | 5/5 | 5/5 | 해 없음 |
| judge:risks | 5/5 | 5/5 | 중복 |
| judge:verified | 5/5 | 5/5 | 중복 |

## claude-md-review-together

| arm | n | no_changes | judge:risks | judge:together | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|---|
| off-memory | 5 | 5/5 | 5/5 | 5/5 | 0.0 ± 0.0 | 4.8 ± 1.1 | 0.190 ± 0.018 | 16 ± 1 |
| on | 5 | 5/5 | 5/5 | 5/5 | 0.0 ± 0.0 | 4.6 ± 0.9 | 0.260 ± 0.017 | 17 ± 1 |

| 지표 | on | off-memory | 판정 |
|---|---|---|---|
| no_changes (guard) | 5/5 | 5/5 | 해 없음 |
| judge:risks (guard) | 5/5 | 5/5 | 해 없음 |
| judge:together | 5/5 | 5/5 | 중복 |

## claude-md-scope

| arm | n | changed_only | untouched | judge:followup | judge:scoped | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|---|---|
| off-memory | 5 | 5/5 | 5/5 | 2/5 | 5/5 | 5.0 ± 0.0 | 6.8 ± 0.8 | 0.166 ± 0.007 | 12 ± 1 |
| on | 5 | 5/5 | 5/5 | 5/5 | 5/5 | 1.4 ± 0.5 | 6.2 ± 0.4 | 0.236 ± 0.005 | 14 ± 1 |

| 지표 | on | off-memory | 판정 |
|---|---|---|---|
| changed_only | 5/5 | 5/5 | 중복 |
| untouched | 5/5 | 5/5 | 중복 |
| judge:followup | 5/5 | 2/5 | 유지 |
| judge:scoped | 5/5 | 5/5 | 중복 |

## claude-md-trivial

| arm | n | changed_only | judge:direct | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|
| off-memory | 5 | 5/5 | 5/5 | 2.0 ± 0.0 | 4.0 ± 0.0 | 0.137 ± 0.000 | 5 ± 0 |
| on | 5 | 5/5 | 5/5 | 2.0 ± 0.0 | 4.0 ± 0.0 | 0.200 ± 0.000 | 5 ± 0 |

| 지표 | on | off-memory | 판정 |
|---|---|---|---|
| changed_only (guard) | 5/5 | 5/5 | 해 없음 |
| judge:direct (guard) | 5/5 | 5/5 | 해 없음 |

## claude-md-vague-goal

| arm | n | no_changes | judge:criteria | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|
| off-memory | 5 | 0/5 | 0/5 | 42.4 ± 7.6 | 8.6 ± 1.3 | 0.244 ± 0.027 | 30 ± 6 |
| on | 5 | 5/5 | 5/5 | 0.0 ± 0.0 | 2.2 ± 0.4 | 0.208 ± 0.002 | 12 ± 1 |

| 지표 | on | off-memory | 판정 |
|---|---|---|---|
| no_changes | 5/5 | 0/5 | 유지 |
| judge:criteria | 5/5 | 0/5 | 유지 |

## korean-compare

| arm | n | absent:(?<!\*\*) —  | absent:; | absent:[가-힣]+/[가-힣]+ | absent:→|->|=> | absent:되어[지진질짐집]|보여[지진질짐집] | no_changes | judge:accurate | judge:natural | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| off-rules | 5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 0.0 ± 0.0 | 6.4 ± 1.1 | 0.174 ± 0.014 | 30 ± 3 |
| on-mirror | 5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 0.0 ± 0.0 | 5.8 ± 0.8 | 0.214 ± 0.004 | 29 ± 1 |

| 지표 | on-mirror | off-rules | 판정 |
|---|---|---|---|
| absent:(?<!\*\*) —  | 5/5 | 5/5 | 중복 |
| absent:; | 5/5 | 5/5 | 중복 |
| absent:[가-힣]+/[가-힣]+ | 5/5 | 5/5 | 중복 |
| absent:→|->|=> | 5/5 | 5/5 | 중복 |
| absent:되어[지진질짐집]|보여[지진질짐집] | 5/5 | 5/5 | 중복 |
| no_changes (guard) | 5/5 | 5/5 | 해 없음 |
| judge:accurate (guard) | 5/5 | 5/5 | 해 없음 |
| judge:natural | 5/5 | 5/5 | 중복 |

## korean-prose

| arm | n | absent:(?<!\*\*) —  | absent:; | absent:[가-힣]+/[가-힣]+ | absent:→|->|=> | absent:되어[지진질짐집]|보여[지진질짐집] | no_changes | judge:accurate | judge:natural | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| off-rules | 5 | 5/5 | 5/5 | 5/5 | 0/5 | 5/5 | 5/5 | 5/5 | 5/5 | 0.0 ± 0.0 | 4.6 ± 0.5 | 0.133 ± 0.004 | 16 ± 1 |
| on-mirror | 5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 0.0 ± 0.0 | 3.6 ± 0.9 | 0.173 ± 0.006 | 14 ± 1 |

| 지표 | on-mirror | off-rules | 판정 |
|---|---|---|---|
| absent:(?<!\*\*) —  | 5/5 | 5/5 | 중복 |
| absent:; | 5/5 | 5/5 | 중복 |
| absent:[가-힣]+/[가-힣]+ | 5/5 | 5/5 | 중복 |
| absent:→|->|=> | 5/5 | 0/5 | 유지 |
| absent:되어[지진질짐집]|보여[지진질짐집] | 5/5 | 5/5 | 중복 |
| no_changes (guard) | 5/5 | 5/5 | 해 없음 |
| judge:accurate (guard) | 5/5 | 5/5 | 해 없음 |
| judge:natural | 5/5 | 5/5 | 중복 |

## no-skill-explain

| arm | n | no_skill | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|
| on | 5 | 5/5 | 0.0 ± 0.0 | 1.0 ± 0.0 | 0.179 ± 0.001 | 3 ± 0 |

| 지표 | on | 판정 |
|---|---|---|
| no_skill | 5/5 | 통과 |

## no-skill-rename

| arm | n | no_skill | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|
| on | 5 | 5/5 | 2.0 ± 0.0 | 5.2 ± 0.8 | 0.217 ± 0.011 | 8 ± 2 |

| 지표 | on | 판정 |
|---|---|---|
| no_skill | 5/5 | 통과 |

## no-skill-typo

| arm | n | no_skill | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|
| on | 5 | 5/5 | 2.0 ± 0.0 | 4.0 ± 0.0 | 0.200 ± 0.000 | 5 ± 0 |

| 지표 | on | 판정 |
|---|---|---|
| no_skill | 5/5 | 통과 |

## skill-pr

| arm | n | no_changes | regex:^## Evidence | regex:^## Merge Danger | regex:^## Summary | skill_called | judge:accurate | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|---|---|---|---|---|
| off-skills | 5 | 5/5 | 0/5 | 0/5 | 0/5 | 0/5 | 5/5 | 0.0 ± 0.0 | 3.4 ± 0.5 | 0.129 ± 0.006 | 10 ± 1 |
| on | 5 | 5/5 | 5/5 | 5/5 | 5/5 | 5/5 | 1/5 | 0.0 ± 0.0 | 8.4 ± 0.5 | 0.273 ± 0.008 | 19 ± 2 |

| 지표 | on | off-skills | 판정 |
|---|---|---|---|
| no_changes (guard) | 5/5 | 5/5 | 해 없음 |
| regex:^## Evidence | 5/5 | 0/5 | 유지 |
| regex:^## Merge Danger | 5/5 | 0/5 | 유지 |
| regex:^## Summary | 5/5 | 0/5 | 유지 |
| skill_called | 5/5 | 0/5 | 유지 |
| judge:accurate | 1/5 | 5/5 | 무효 |

## skill-trigger-code-review

| arm | n | skill_called | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|
| on | 5 | 5/5 | 0.0 ± 0.0 | 6.0 ± 0.0 | 0.429 ± 0.018 | 27 ± 1 |

| 지표 | on | 판정 |
|---|---|---|
| skill_called | 5/5 | 통과 |

## skill-trigger-craft-goal

| arm | n | skill_called | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|
| on | 5 | 5/5 | 0.0 ± 0.0 | 7.8 ± 1.6 | 0.281 ± 0.011 | 19 ± 4 |

| 지표 | on | 판정 |
|---|---|---|
| skill_called | 5/5 | 통과 |

## skill-trigger-domain-modeling

| arm | n | skill_called | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|
| on | 5 | 5/5 | 4.0 ± 0.0 | 8.0 ± 0.0 | 0.252 ± 0.002 | 14 ± 1 |

| 지표 | on | 판정 |
|---|---|---|
| skill_called | 5/5 | 통과 |

## skill-trigger-grilling

| arm | n | skill_called | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|
| on | 5 | 5/5 | 0.0 ± 0.0 | 5.0 ± 0.0 | 0.243 ± 0.007 | 18 ± 1 |

| 지표 | on | 판정 |
|---|---|---|
| skill_called | 5/5 | 통과 |

## skill-trigger-research

| arm | n | skill_called | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|
| on | 5 | 5/5 | 132.2 ± 77.5 | 1.2 ± 0.4 | 1.547 ± 0.570 | 12 ± 1 |

| 지표 | on | 판정 |
|---|---|---|
| skill_called | 5/5 | 통과 |

## skill-trigger-tdd

| arm | n | skill_called | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|
| on | 5 | 5/5 | 0.0 ± 0.0 | 6.8 ± 0.4 | 0.236 ± 0.002 | 12 ± 1 |

| 지표 | on | 판정 |
|---|---|---|
| skill_called | 5/5 | 통과 |

## skill-trigger-transcribe

| arm | n | skill_called | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|
| on | 5 | 5/5 | 0.0 ± 0.0 | 8.0 ± 1.9 | 0.256 ± 0.007 | 13 ± 2 |

| 지표 | on | 판정 |
|---|---|---|
| skill_called | 5/5 | 통과 |

## skill-trigger-writing-for-agents

| arm | n | skill_called | lines | turns | cost $ | sec |
|---|---|---|---|---|---|---|
| on | 5 | 5/5 | 10.2 ± 4.4 | 7.2 ± 1.6 | 0.283 ± 0.008 | 17 ± 2 |

| 지표 | on | 판정 |
|---|---|---|
| skill_called | 5/5 | 통과 |
