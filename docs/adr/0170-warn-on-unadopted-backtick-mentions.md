# 0170 — 2026-12-03 adopt와 re-pin이 backtick으로만 쓴 upstream skill을 경고하고, check-integrity는 한국어 조사가 붙은 "skill"도 읽음

ADR 0165 후속의 세 번째 문제를 고쳤다. `next-performance`는 `` `next-bundle-optimizer` in audit mode ``처럼 "skill"이라는 낱말 없이 skill에 일을 넘긴다. `bin/check-integrity`는 slash, "skill"이라는 낱말, Skill tool 중 하나가 붙은 이름만 참조로 보므로, 넘겨받는 skill이 들어오지 않았어도 아무 경고가 없었다.

이제 `bin/adopt`와 `bin/re-pin`이 `copied` item을 들여온 직후, 그 파일들에서 backtick 안의 이름을 모은다. 그중 그 upstream에 같은 이름의 skill이나 plugin 디렉터리가 있는데 이 repo에 설치되지 않은 것이 있으면 경고한다. 설치되었다고 보는 것은 `user/shared/skills`의 skill, item과 같은 디렉터리에 있는 skill(template item이면 그 template의 skill), `user/shared/plugins`에 선언한 plugin이다. 두 도구 모두 upstream clone을 이미 갖고 있어서 실제 upstream 이름과 비교할 수 있다. 실제 vercel/next.js(`bdd0d4f1`)에 대고 돌려 보니, `next-bundle-optimizer`를 뺀 사본에서는 `next-performance`에 경고가 나왔고 지금 repo의 next.js skill 7개에서는 경고가 하나도 나오지 않았다.

조사하다가 `check-integrity`의 버그도 찾았다. 이름 뒤에 "skill"이 오는지 보는 두 패턴이 `skills?\b`로 끝났다. Python은 한글을 word 문자로 보므로 "`x` skill을"처럼 조사가 붙으면 `\b`가 맞지 않고, 이 repo의 herdr skill 5곳이 검사에서 빠져 있었다. 끝을 영문자, 숫자, 밑줄이 뒤따르지 않는 조건으로 바꿨다. 지금 5곳은 모두 설치된 skill을 가리키므로 새 오류는 없다.

## Considered Options

- `check-integrity`에 "hand off to `x`", markdown link 같은 문형을 정규식으로 더하기: 설치된 skill 이름이 backtick 안에 있는데 지금 검사가 놓치는 곳이 68곳이었고 문형이 제각각이다. "in audit mode"처럼 처음 보는 문형은 계속 놓친다.
- 조사 버그만 고치고 backtick 위임은 손으로 확인하기: ADR 0165에서 손으로 확인했지만, 매번 기억해야 한다.

## 한계

`check-integrity`는 여전히 offline이라 upstream 이름을 모른다. 그래서 들인 뒤 로컬에서 skill을 지우면, backtick으로만 그 skill을 가리키던 다른 skill의 참조가 끊겨도 잡지 못한다.
