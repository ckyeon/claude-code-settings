# 0206 — 2026-12-24 전역 MCP server 4개와 plugin 8개의 pin을 옮긴다

`bin/check-updates --deep`이 찾은 변경을 검토하고 `inspired-by` 항목 12개의 pin을 옮긴다. MCP 등록 명령과 plugin 설치 명령은 모두 그대로다.

- **`fetch`** (`27190e14`): 작게 압축한 응답으로 과도하게 읽게 만드는 문제(GHSA-hv7x-73r7-c6pf)를 2026.12.11에서 고쳤다. 이 기기는 2026-12-24에 2026.12.18을 실행하고 있었다.
- **`sequential-thinking`** (`27190e14`): 종료 처리, 의존성, license 문서가 바뀌었다.
- **`github`** (`66db608f`): 기본 toolset에 `update_issue_status`와 `get_file_blame`이 더해졌다. 앞의 것은 issue를 닫을 수 있지만 `issue_write`로도 할 수 있던 일이다.
- **`context7`** (`2c64c49a`): `query-docs`가 `version`을 받는다. client가 보내는 대화 ID를 분석용으로 받기 시작했는데, upstream 코드의 주석은 Claude Code가 이 값을 보내지 않는다고 적는다. 통신을 직접 확인하지는 않았다.
- **`remotion`** (`64def5e6`): `remotion-best-practices` 등에 중복으로 들어 있던 파일이 없어졌다. README가 plugin을 복사해 두지 않는 이유로 그 중복과 크기를 들었으므로, 설치와 업데이트를 plugin CLI가 맡는다는 이유로 바꾼다. license skill이 사용자의 동의를 받아 구매와 팀원 관리를 돕는다.
- **`claude-plugins-official`의 plugin 7개** (`c9308d8f`): 내용 변경이 없다.
