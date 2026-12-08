# 0173 — 2026-12-08 transcribe가 캐시 위치를 시작할 때 한 번만 구함

`transcribe.py`의 캐시 디렉터리 이름은 원본 파일의 경로, 크기, mtime으로 정해진다(ADR 0133). 그런데 이 위치를 `transcribe()`, 오류 안내 `_resume_hint()`, 마지막 캐시 정리에서 따로 구했고, 그때마다 원본을 다시 `stat()`했다. 그래서 전사가 도는 동안 원본 이름이 바뀌면 두 가지 문제가 났다. 결과를 저장한 다음 캐시 정리에서 `FileNotFoundError`로 끝나 종료 코드가 0이 아니었고 캐시도 남았다. 이름이 바뀐 뒤 API 오류가 나면 다시 실행하라는 안내 대신 traceback이 나왔다. 앞의 경우는 다른 프로젝트 세션이 실제로 겪고 inbox에 건의로 남겼다(ADR 0098). `docs/research/implicit-state-machines-prompt.md`의 프롬프트를 시험한 결과(ADR 0172)에도 같은 finding이 있었다.

이제 `main()`이 원본을 확인한 다음 캐시 위치를 한 번 구하고, 그 값을 `transcribe()`, `_resume_hint()`, 마지막 정리에 넘긴다. 고치기 전과 후의 코드를 가짜 전사 함수로 비교했다.

| 상황 | 고치기 전 | 고친 뒤 |
|---|---|---|
| 청크를 다 받은 뒤 이름이 바뀜 | 결과 저장, `FileNotFoundError`, 캐시 남음 | 결과 저장, exit 0, 캐시 지움 |
| 이름이 바뀐 다음 API 오류 | `FileNotFoundError` traceback | 재실행 안내와 함께 exit 1, 캐시 남음 |

## Considered Options

- 건의의 두 번째 제안인 SKILL.md에 "전사 중에는 원본 이름을 바꾸지 않는다"를 더하는 것: 이 수정으로 이름을 바꿔도 실패하지 않으므로 받지 않았다.

## Consequences

- 이름이 바뀐 뒤 오류가 나면, 안내가 가리키는 캐시는 옛 경로로 만든 것이다. 새 이름으로 다시 실행하면 다른 캐시 위치를 구하므로 끝낸 청크를 다시 요청한다. 캐시 위치가 원본 경로로 정해지는 한 남는 경우다.
- frontmatter의 `title`과 `source`는 실행을 시작할 때의 이름을 쓴다. 건의도 이것을 예상한 동작으로 보았다.
