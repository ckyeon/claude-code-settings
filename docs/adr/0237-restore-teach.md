# 0237 — 2027-01-01 `teach` skill을 되살린다

ADR 0217에서 지운 `teach` skill을 다시 둔다. 사용자는 이 skill을 직접 만든 것으로 잘못 알고 지우자고 했다. 실제로는 mattpocock/skills에서 들여온 사본이다. ADR 0217의 결정은 여기서 끝난다.

지우기 직전의 파일 6개를 git 이력에서 그대로 꺼냈다. 출처를 적은 sidecar도 함께 돌아왔고, pin은 mattpocock/skills의 다른 skill과 같은 `688f28b1`이다. upstream의 그 commit과 비교하니 내용이 같았고, 2026-12-28의 upstream HEAD까지 이 폴더에 바뀐 것이 없었다.

ADR 0217이 함께 바꾼 것도 되돌렸다.

- `CLAUDE.md`에 `/teach`를 이 repo 밖에서 돌리라는 guardrail을 다시 넣었다.
- `bin/check-integrity`가 skill로 보지 않는 이름 목록에서 `teach`를 뺐다. 이제 `/ask-matt`가 안내하는 `/teach`가 실제로 있다. 이 예외를 확인하던 시험 2개도 뺐다.
