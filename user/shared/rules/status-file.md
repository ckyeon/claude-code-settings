# STATUS.md

**적용:** 작업하는 git repo의 root에 `STATUS.md`가 있거나 그 파일을 새로 만들 때 이 규칙을 따른다.

`STATUS.md`는 프로젝트의 지금 상태를 적은 파일이다. Claude Code가 고치고, claude.ai는 데스크톱 앱의 folder 연결로 읽기만 한다. claude.ai는 git log를 보지 못하므로, 다른 agent가 알아야 할 상태는 이 파일에 있어야 한다.

## 읽기

- 세션을 시작하면 사용자의 첫 요청을 다루기 전에 `STATUS.md`를 읽는다.
- `STATUS.md`는 "갱신" 날짜 시점의 기록이다. git log나 code와 다르면 git log와 code를 따르고, 다른 점을 사용자에게 말하고, `STATUS.md`를 고친다.

## 고치는 때

- 할 일 하나를 끝내거나 새 할 일이 생기면 고친다. 고칠 때마다 "갱신" 날짜를 오늘로 바꾼다.
- main branch에서만 고친다. 다른 branch나 worktree에서 한 일은 main에 merge한 뒤 반영한다.
- 작업 commit 다음에, main에 들어간 그 commit의 hash를 적어 고친다. 이 수정을 commit하는 때는 그 프로젝트의 commit 규칙을 따른다.

## 쓰는 법

절의 이름, 순서, 개수는 아래 그대로 둔다. 각 절은 하위 절 없이 줄 목록으로 쓴다.

```markdown
# 상태

갱신: YYYY-MM-DD

## 목표
## 지금 상태
## 다음 할 일
## 정한 것
## 최근 끝낸 일
## 자세한 문서
```

- 상태를 사실로 쓴다. "X를 한다"가 아니라 "X가 남았다"로 쓰고, 작업 지시는 CLAUDE.md에 둔다.
- 진행 중인 일은 "지금 상태"에 main에서 끝낸 부분과 남은 부분으로 나눠 적는다.
- "다음 할 일"은 우선순위 순으로 한 줄에 하나씩 적는다. 조건이 붙은 일은 줄 앞에 조건을 적고, 막힌 일은 줄 끝에 `막힘:`과 기다리는 것을 적는다.
- "정한 것"에는 다음 할 일이 따르는 결정만, 이유 한 줄과 결정 문서 경로를 붙여 적는다. 나머지 결정은 결정 문서에만 둔다.
- "최근 끝낸 일"은 ``- YYYY-MM-DD 한 줄 요약 `hash` `` 형식으로 최근 것부터 적고, 오래된 줄은 지운다. 그보다 앞의 기록은 git log가 맡는다.
- 자세한 내용은 문서에 두고, "자세한 문서"에는 경로와 한 줄 설명만 적는다.
- 공개 repo에서는 공개해도 되는 내용만 적는다.

## auto memory

- 프로젝트 상태는 auto memory의 `project` memory 대신 `STATUS.md`에 적는다. 공개 repo에서 공개할 수 없는 상태만 auto memory에 둔다.
- `STATUS.md`를 처음 만들 때 그 프로젝트의 `project` memory를 하나씩 나눈다. 지금 상태는 `STATUS.md`로, 오래 유효한 결정은 결정 문서로, 작업 지시는 CLAUDE.md로 옮긴다. 공개할 수 없는 것은 auto memory에 남기고, 이미 끝난 것은 지운다.

## HANDOFF.md

claude.ai에서 만든 `HANDOFF.md`는 계획을 한 번 넘기는 문서다. 그 계획을 받은 첫 구현 세션이 필요한 내용을 `STATUS.md`와 결정 문서로 옮기고 `HANDOFF.md`를 지운다.
