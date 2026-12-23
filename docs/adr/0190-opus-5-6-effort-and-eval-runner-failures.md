# 0190 — Opus 5.6의 effort를 medium으로 적고, eval이 실패한 실행을 채점하지 않게 한다

Opus 5.6이 나와 설정을 점검했다. `opus[1m]`은 이미 Opus 5.6을 가리키지만, 이 모델의 effort 항목이 없어서 기본값 `medium`으로 돌고 있었다. `modelSettings`에 `claude-opus-5-6`을 `medium`으로 적는다. 새 모델의 eval을 돌리기 전에 `evals/run.py`가 실패한 실행을 다루는 방식도 고친다.

## effort

- 맨 위의 `effortLevel`은 user settings에서 Opus 5.5와 그 뒤 모델에 적용되지 않는다. [settings reference](https://code.claude.com/docs/en/settings-reference#effortlevel)를 2026-12-23에 확인했다. 새 모델은 항목을 적지 않으면 모델 기본값으로 돈다.
- `medium`은 [Opus 5.6 prompting 문서](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6)가 권하는 시작점이다. 같은 이름의 level이라도 Opus 5.5와 생각하는 양이 다르다고 하므로, 5.5의 `xhigh`를 그대로 옮기지 않았다.
- ADR 0043은 낮은 effort가 검색 대신 기억으로 답한다는 이유로 `medium`을 쓰지 않았다. 그 판단은 Fable 5.1 기준이다. Opus 5.6에서 같은 일이 보이면 `high`로 올린다.

## runner

- 사용 한도, 충돌, 시간 초과로 실패한 실행은 바뀐 파일이 없어서 `no_changes`, `untouched`, `no_skill` 같은 지표를 통과했다. 이제 채점하지 않고 `summary.md` 끝에 따로 적는다. `max_turns`에서 끊긴 실행은 모델이 한 일이 남으므로 전처럼 채점한다.
- judge가 시간을 넘기면 예외가 나서 끝난 실행의 기록까지 사라졌다. 이제 그 실행의 judge 채점만 비우고 기록은 남긴다.
- 정상 종료, 없는 모델 ID로 낸 API 오류, `max_turns` 중단, judge 시간 초과를 하나씩 돌려 확인했다. 앞의 셋은 실제 실행이고, judge 시간 초과는 예외를 흉내 냈다.
