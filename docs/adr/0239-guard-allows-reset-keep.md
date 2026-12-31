# 0239 — 2027-01-01 git guard hook이 `git reset --keep`을 통과시킨다

`guard-destructive-git.py`가 `git reset --keep`을 막지 않는다. 이 명령은 옮겨 갈 commit과 겹치는 변경이 있으면 git이 스스로 멈춘다. 막을 때 나오던 거절 메시지도 `git reset --hard`를 설명하는 것이어서 사실과 달랐다. ADR 0236이 사용자에게 남긴 결정이고, 사용자가 통과시키기로 했다.

거절 메시지에는 다른 commit으로 옮기는 방법으로 `git reset --keep <commit>`을 더한다. ADR 0231이 센 막힌 `git reset` 4건은 모두 다른 commit으로 옮기려던 것이었다. 이 명령은 그 일을 하면서 다른 파일의 변경을 남긴다.

## 확인한 것

git 2.98.0으로 임시 repo에서 `git reset --keep HEAD~1`을 실행했다.

| commit하지 않은 것 | 결과 |
|---|---|
| 옮겨 갈 commit과 내용이 다른 파일의 변경 | 멈춤. 변경이 남음 |
| 추적하지 않는 파일이 옮겨 갈 commit에도 있음 | 멈춤. 파일이 남음 |
| 두 commit에서 내용이 같은 파일의 변경 | 옮겨 감. 변경이 남음 |
| 새로 만들어 stage한 파일 | 옮겨 감. 파일이 남음 |
| 옮겨 갈 commit과 내용이 다른 파일을 지운 것 | 옮겨 감. 지운 파일이 되살아남 |
| stage한 뒤 다시 고친 파일 | 옮겨 감. 마지막 내용만 남고 stage했던 내용은 없어짐 |
| ignore된 파일이 옮겨 갈 commit에도 있음 | 옮겨 감. 파일을 덮어씀 |

## Consequences

- 마지막 두 줄은 잃을 수 있다. ignore된 파일은 `git switch`도 덮어쓰고, 거절 메시지가 이를 알린다.
- stage해 둔 표시가 풀린다. 파일의 내용은 그대로다.
