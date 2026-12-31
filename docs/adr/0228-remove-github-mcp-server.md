# 0228 — 2026-12-31 MCP server `github`를 지운다

MCP server `github`의 선언을 지우고 이 기기의 등록도 지운다. 이 server의 README는 `gh`를 대신하는 것이라고 적었는데, 실제로 쓴 것은 `gh`였다. 남아 있는 세션 기록(2026-10-28부터 2026-12-30까지)에서 `gh`를 쓴 Bash 호출은 774번이고, 이 server를 부른 것은 21번이다. 사용자가 지우기로 했다.

- 21번은 모두 세션 하나가 코드를 검색하면서 부른 것이다. 이 일은 `gh search code`로도 할 수 있다. 공개 repo에서 검색 하나를 두 방법으로 돌려 보니 같은 파일이 나왔다.
- PAT(personal access token)의 종류와 scope를 README에 적기로 한 ADR 0034가 여기서 끝난다. 그 문구를 고친 ADR 0038과 0050, 마지막으로 pin을 옮긴 ADR 0206에서는 이 server에 관한 부분만 끝난다.
- ADR 0125의 규칙은 그대로다. header에 secret을 넣는 원격 server는 계속 `claude mcp add`로 등록하고 이 repo에 선언한다. 지금 그런 server는 `context7` 하나다.

## Consequences

- 이 기기의 모든 세션에 실리던 이 server의 안내문과 tool 이름이 없어진다.
- 다른 Mac에는 등록이 남는다. 그 Mac에서 `claude mcp remove github -s user`를 실행하면 지워진다.
- 새 기기에서 발급해 넣을 secret이 하나 줄었다. `docs/SECRETS.md`에서 PAT 행을 지웠다.
- 등록을 지워도 PAT는 GitHub에서 계속 유효하고, Claude Code가 만드는 설정 백업에 값이 남을 수 있다. 그래서 사용자가 GitHub의 Settings > Developer settings > Personal access tokens > Tokens (classic)에서 PAT를 지워야 한다.
- 같은 PAT를 넣어 둔 다른 도구가 있으면, PAT를 지울 때 그 도구의 GitHub 연결도 끊긴다.
- `gh`와 `git push`는 OAuth token으로 따로 로그인하므로 PAT를 지워도 그대로 동작한다.
- `gh`를 설치하고 로그인하는 절차는 아직 이 repo에 없다. 새 기기에서는 따로 해야 한다.
- 파일 내용을 보내 secret이 있는지 검사하는 `run_secret_scanning`은 이 server에 있고 `gh`에는 없다. 쓴 기록은 없다.
- 다시 필요하면 commit `311d5f1`의 `user/shared/mcp/github/README.md`에 등록 명령과 PAT scope가 있다.
