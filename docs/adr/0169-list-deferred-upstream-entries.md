# 0169 — 2026-12-03 들이기를 미룬 upstream skill을 check-updates가 매번 보고함

ADR 0165 후속의 두 번째 문제를 고쳤다. `--deep`의 구조 scan은 pin과 비교 대상 사이에 생긴 entry만 NEW로 보고한다. 그래서 들일지 미뤄 둔 skill도 그 source의 pin이 skill이 생긴 commit을 지나면 다시 보고되지 않았다. `next-bundle-optimizer`는 ADR 0069에서 미뤄진 뒤 이렇게 두 달 가까이 빠져 있었다.

이제 미룬 entry를 `docs/deferred-upstream.json`에 source, path, 그 결정을 기록한 ADR 번호와 함께 적는다. `bin/check-updates`는 fast와 `--deep` 모두 실행할 때마다 이 목록을 출력하고, `deep.json`에도 `deferred`로 넣는다. 이미 들인 entry에는 들인 위치를 붙이고 목록에서 지우라고 안내한다. 파일 형식이 틀리면 exit 2로 끝난다. entry가 있다는 것만으로는 exit code가 바뀌지 않는다.

check-updates skill은 미룬 entry를 네 번째 분류로 보여 주고, entry마다 들일지, 건너뛸지, 계속 미룰지 다시 묻는다. 사용자가 NEW entry를 미루면 그 결정을 기록한 ADR과 같은 commit에서 파일에 더하고, 들이거나 건너뛰기로 정하면 지운다. 파일은 빈 목록으로 시작한다. `next-bundle-optimizer`는 ADR 0165에서 들였고, ADR 0124의 `software-factory`는 들이지 않기로 한 결정이다. `software-factory`가 안정된 디렉터리로 옮겨지면 새 path가 NEW로 보고된다.

## Considered Options

- 절차만 문서화하기: 미룰 때 ADR 후속에 적고 다음 점검 때 ADR을 찾아보라고 skill에 적는다. ADR 0069도 "다음 점검에서 다시 본다"고 적었지만 다시 보지 않았다.
- 들이지 않은 upstream entry를 매번 모두 보고하기: 일부러 들이지 않은 entry까지 매번 다시 나온다. pin과 비교 대상을 비교하는 지금 설계가 피하려던 잡음이다.
