# 0193 — claude.ai 개인 설정에서 한국어 규칙을 빼고, STATUS.md가 오래됐는지는 commit 순서로 본다

사용자가 claude.ai 개인 설정에서 "한국어 글쓰기" 절을 뺐다. `claude-ai/instructions.md`에서도 빼고, 이 사본의 선언을 `claude-ai/copies.json`에서 지운다. ADR 0180은 이 절을 개인 설정에 두기로 했는데, 그 부분을 이 ADR이 대체한다. ADR 0192에 이 절이 그대로라고 적은 것은 확인하지 않고 적은 것이라 틀렸다.

함께 `STATUS.md`가 오래됐는지 보는 기준을 날짜에서 commit 순서로 바꾼다. ADR 0192의 날짜 비교는 `STATUS.md`를 고친 날에 이어서 한 작업을 놓치고, 자정을 넘겨 commit하면 빠진 작업이 없어도 알린다. commit하지 않은 수정이 있거나 commit 기록을 볼 수 없을 때만 날짜를 쓴다.

## 한국어 규칙을 뺀 이유

- 규칙이 없을 때 모델이 한국어를 얼마나 잘 쓰는지 확인하려고 한다.
- 규칙이 있어도 사용자는 어차피 `korean-review` skill을 부른다. 그래서 개인 설정의 사본이 더하는 것이 적다.

## Consequences

- claude.ai 대화에는 한국어 규칙이 항상 적용되지 않는다. 글을 리뷰할 때 불리는 `korean-review` skill에는 규칙의 사본이 그대로 있다.
- `korean-writing.md`를 고칠 때 맞출 사본은 `korean-review` 하나다. 개인 설정을 다시 붙여 넣을 일은 없다.
