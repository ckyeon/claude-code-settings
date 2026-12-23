# 0197 — 2026-12-23 cloud setup script가 기기의 원본을 덮어쓰지 않게 한다

ADR 0196의 script를 리뷰해 결함 하나를 찾았다. 기기에서 `cloud/environment-setup.sh`를 실행하면 `cloud/install.sh`는 symlink를 보고 멈추지만, 이어지는 실패 안내문이 symlink를 따라가 `user/shared/CLAUDE.md`를 덮어썼다. 이제 `environment-setup.sh`가 맨 먼저 symlink를 확인하고, 있으면 아무것도 쓰지 않고 exit code 1로 끝낸다.

ADR 0196은 `cloud/install.sh`의 거부만으로 기기의 링크를 건드리지 않는다고 적었지만, 그 말은 `cloud/install.sh`를 직접 실행할 때만 맞았다.

함께 고친 것은 다음과 같다.

- 실패 안내문이 일부만 복사된 경우에도 맞도록 "전부 또는 일부"를 설치하지 못했다고 쓴다.
- 기기에서 실행한 경우, `rules/`가 링크인 경우, clone은 됐지만 복사에 실패한 경우를 시험에 더했다.
- coordinator 시험의 단서와, README의 빠지거나 부정확한 서술을 고쳤다.

## Consequences

- 실패한 실행도 cache된다. clone이 한 번 실패하면 약 이틀 동안 새 세션이 모두 안내문만 받는다. exit code 0으로 끝내 세션을 시작하게 한 대가이고, 안내문이 다시 시도하는 방법을 알려 준다.
- environment에 이미 붙여 넣은 이전 script도 cloud에서는 같은 파일을 복사한다. 달라지는 것은 일부만 복사됐을 때의 안내문뿐이다.
