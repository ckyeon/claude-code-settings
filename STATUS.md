# 상태

갱신: 2026-12-31

## 목표

- 새 기기나 cloud 세션에서 이 repo와 그 안의 문서만으로 같은 Claude Code 환경을 만든다.

## 지금 상태

- 2026-12-31에 이 기기에서 `bin/check-integrity`와 `bin/check-machine`에 오류가 없었다.
- cloud environment의 setup script가 전역 지시문을 cloud 세션에 넣는다. 2026-12-23에 Project의 cloud thread가 세 파일을 모두 읽는 것을 확인했다. 이 environment를 고르지 않은 세션과 Project에는 닿지 않고, 한 번 시험했을 때 Project의 coordinator에도 닿지 않았다.
- 전역 규칙 `adr.md`가 모든 프로젝트에 Nygard 방식의 ADR을 쓰게 한다. 2026-12-31에 임시 repo 네 개에서 의도대로 동작했다. 같은 날 push했고, cloud 세션이 이 규칙을 읽는지는 확인하지 않았다.
- 기본 모델은 Opus 5.6, effort는 `xhigh`다. 이 모델의 eval은 `medium`에서 돌렸고, 해롭다고 볼 설정은 나오지 않았다.

## 다음 할 일

- MCP server `sequential-thinking`을 지울지 정하는 일이 남았다. 막힘: 사용자의 결정.
- 설정 `skipDangerousModePermissionPrompt`를 지울지 정하는 일이 남았다. 막힘: 사용자의 결정.
- 내용이 같은 `user/mac`과 `user/linux`를 합칠지 정하는 일이 남았다. 막힘: 사용자의 결정.
- git guard hook이 `git reset --keep`을 계속 막을지 정하는 일이 남았다. 막힘: 사용자의 결정. ADR 0236
- 등록을 지운 MCP server `github`의 PAT를 GitHub에서 지우는 일이 남았다. 막힘: 사용자의 작업. ADR 0228
- `edit-by-transcript`의 `render.py --subtitles`가 자막 단어를 빠뜨리는 문제를 고치는 일이 남았다. whisper 전사로 시험한 문장 195개 가운데 18개에서 나왔다.
- `gh`를 설치하고 로그인하는 방법을 `docs/machine-setup.md`에 적는 일이 남았다.
- Herdr desktop app을 설치하는 방법을 `docs/machine-setup.md`에 적는 일이 남았다.
- 다른 Mac에서 2026-12-31의 변경을 받으면: 지운 plugin, MCP server, herdr script, 끊어진 link를 그 Mac에서 지우는 일이 남았다. 명령은 ADR 0225, 0228, 0230, 0233에 있다.
- 다음 모델이 나오면: eval 채점 기준 두 개(`accurate`, `defines`)를 고칠지 정하는 일이 남았다. 이유는 ADR 0194에 있다.
- claude.ai 대화에서 한국어 규칙 없이 쓴 글의 품질 확인이 남았다. 이유는 ADR 0193에 있다.
- 2027년 1월 말: user scope로 옮긴 `ffmpeg-recipes`와 `edit-by-transcript`가 불렸는지 확인하는 일이 남았다. 불리지 않았으면 지운다. ADR 0218
- `code-review` skill이 파일 수십 개짜리 diff에서 파일을 건너뛰거나 줄 위치를 틀리면: open-code-review와의 비교 시험이 남았다. 방법은 ADR 0191에 있다.

## 정한 것

- cloud에는 전역 `CLAUDE.md`와 rule 세 개만 원본 그대로 복사한다. skill, hook, plugin은 필요해질 때 정한다. ADR 0196, ADR 0213
- eval은 평소 쓰는 effort인 `xhigh`로 돌린다. 평소 조건에서 설정이 효과가 있는지 보려는 것이다. ADR 0216

## 최근 끝낸 일

- 2026-12-31 ADR 0225부터 0235까지의 변경을 다시 검토해 고침
- 2026-12-31 실제 동작과 어긋난 안내 둘과 도구 둘을 고침
- 2026-12-31 쓰이지 않는 effort 값, 끝난 노트북 이전 문서, 필요 없는 `.gitkeep`을 지움
- 2026-12-31 subagent의 이름과 시간을 틀리게 보여 주던 status line script를 지움
- 2026-12-31 `edit-by-transcript`가 잰 무음을 대부분 빠뜨리던 버그를 고침
- 2026-12-31 git guard hook이 이름을 적은 파일 되돌리기는 통과시키고 폴더 되돌리기는 막게 함
- 2026-12-31 herdr TUI용 skill과 hook, agent 여럿을 운영하는 fleet skill을 지움
- 2026-12-31 쓰지 않는 plugin 셋(`hookify`, `codex`, `typescript-lsp`), MCP server `github`, skill `craft-goal`, eval 조건 `off-all`을 지움
- 2026-12-31 ADR 0215부터 0223까지의 변경을 다시 검토해 고침
- 2026-12-31 공개 문서에서 다른 프로젝트를 이름 대신 일반적인 말로 적음

## 자세한 문서

- `README.md`: 설치, 설정 변경, template 사용 방법.
- `docs/scope.md`: 항목별 관리 수준과 범위 밖 목록.
- `docs/machine-setup.md`: 기기마다 따로 하는 설정.
- `cloud/README.md`: cloud 세션에 지시문을 넣는 순서.
- `docs/adr/`: 모든 결정 기록.
- `docs/research/`: 결정에 쓴 조사와 출처.
- `docs/PROVENANCE.md`: 외부에서 들인 항목의 출처 기록 방식.
- `evals/README.md`: eval 실행과 판정 방법.
