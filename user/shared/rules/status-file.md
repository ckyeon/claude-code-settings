# STATUS.md

**적용:** 작업하는 git repo의 root에 `STATUS.md`가 있거나 그 파일을 새로 만들 때 이 규칙을 따른다.

`STATUS.md`는 프로젝트의 지금 상태를 적은 파일이다. Claude Code가 고치고, claude.ai는 데스크톱 앱의 folder 연결로 읽기만 한다. claude.ai는 git log를 보지 못하므로, 다른 agent가 알아야 할 상태는 이 파일에 있어야 한다.

## 읽기

- 세션을 시작하면 사용자의 첫 요청을 다루기 전에 `STATUS.md`를 읽는다.
- `STATUS.md`는 "갱신" 날짜 시점의 기록이다. git log, code, 그 밖의 실제 상태와 다르면 실제 상태를 따르고, 다른 점을 사용자에게 말하고, `STATUS.md`를 고친다.

## 고치는 때

- 할 일 하나를 끝내거나 새 할 일이 생기면 고친다. repo의 skill이 고치게 할 때도 이 규칙을 따른다. 고칠 때마다 "갱신" 날짜를 오늘로 바꾼다.
- main branch에서만 고친다. 다른 branch나 worktree에서 한 일은 main에 merge한 뒤 반영한다. main의 working tree에만 있는 변경이 상태를 바꾸면, commit되지 않았다고 밝혀 적는다.
- 작업 commit 다음에, main에 들어간 그 commit의 hash를 적어 고친다. 이 수정을 commit하는 때는 그 프로젝트의 commit 규칙을 따른다.

## 쓰는 법

절의 이름, 순서, 개수는 아래 그대로 둔다. 각 절은 하위 절과 들여 쓴 하위 목록 없이 한 단계 목록으로 쓴다.

```markdown
# 상태

갱신: YYYY-MM-DD

## 목표

- 프로젝트 전체가 이루려는 것 한두 줄.

## 지금 상태

- 지금 되는 것과 알려진 문제.
- 진행 중인 일: main에서 끝낸 부분과 남은 부분.

## 다음 할 일

- 우선순위 순으로 한 줄에 하나.
- 조건이면: 그때 할 일.
- 남은 일. 막힘: 기다리는 것.

## 정한 것

- 결정. 이유 한 줄. `docs/decisions.md` "절 이름"

## 최근 끝낸 일

- YYYY-MM-DD 한 줄 요약 `abc1234`

## 자세한 문서

- `docs/경로.md`: 무엇이 있는지 한 줄.
```

- 상태를 사실로 쓴다. "X를 한다"가 아니라 "X가 남았다"로 쓴다.
- 작업 지시는 CLAUDE.md에, 결정은 결정 문서에 둔다. 결정 문서는 ADR이나 `docs/decisions.md`처럼 그 프로젝트가 결정을 적는 문서다. CLAUDE.md나 결정 문서가 없으면 만들고, 새 결정 문서는 `docs/decisions.md`로 만든다.
- "정한 것"에는 다음 할 일이 따르는 결정만 적는다. 이유가 기록에 없으면 그렇다고 적고 사용자에게 묻는다.
- "최근 끝낸 일"은 최근 것부터 보통 5줄, 많아도 10줄까지 적는다. 그보다 앞의 기록은 git log가 맡는다. 따로 된 commit이 없는 일은 그 일이 들어 있는 commit의 hash를 적는다. `STATUS.md`만 바꾼 commit은 적지 않는다.
- 서버나 데이터 폴더처럼 repo 밖에 있는 상태는 확인한 날짜를 붙여 적는다.
- 자세한 내용은 문서에 두고, "자세한 문서"에는 경로와 한 줄 설명만 적는다.
- 파일 전체는 4,000자까지 쓴다. 넘으면 자세한 내용을 문서로 옮겨 줄이고, `suggest-setting` skill로 이 규칙에 건의를 남긴다. 건의에는 넘친 크기와 줄이기 어려웠던 내용을 적는다.
- 공개 repo에서는 공개해도 되는 내용만 적는다.

## auto memory

- 프로젝트 상태는 auto memory의 `project` memory 대신 `STATUS.md`에 적는다. 공개 repo에서 공개할 수 없는 상태만 auto memory에 둔다.
- `STATUS.md`를 처음 만들 때 그 프로젝트의 `project` memory를 하나씩 나눈다. 지금 상태는 `STATUS.md`로, 오래 유효한 결정은 결정 문서로, 작업 지시는 CLAUDE.md로 옮긴다. 공개할 수 없는 것은 auto memory에 남기고, 이미 끝난 것은 지운다.

## HANDOFF.md

claude.ai에서 만든 `HANDOFF.md`는 계획을 한 번 넘기는 문서다. 그 계획을 받은 첫 구현 세션이 필요한 내용을 `STATUS.md`와 결정 문서로 옮기고 `HANDOFF.md`를 지운다.
