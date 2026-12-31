# 0238 — 2027-01-01 MCP server `sequential-thinking`을 지운다

MCP server `sequential-thinking`의 선언을 지우고 이 기기의 등록도 지운다. 남아 있는 세션 기록(2026-10-28부터 2026-12-30까지)에서 이 server가 연결된 세션은 63개인데 한 번도 불리지 않았다. 사용자가 지우기로 했다.

- 이 server는 대신 생각하지 않는다. 모델이 쓴 글을 쌓아 두고 번호와 개수만 돌려준다. 틀린 계산을 적어 넣어 보니 지적 없이 개수만 돌아왔다.
- 이 server가 나온 2024년 11월에는 Claude에 답하기 전에 따로 생각하는 기능이 없었다. 지금은 그 기능이 있고, 같은 세션 63개에서 Claude는 19,359번 생각했다.
- Anthropic은 비슷한 일을 하는 think tool보다 이 기능을 쓰라고 [권한다](https://www.anthropic.com/research/claude-think-tool). "Extended thinking capabilities have improved since its initial release, such that we recommend using that feature instead of a dedicated think tool in most cases."

## Consequences

- 세션마다 이 server가 쓰던 메모리 약 70MB가 없어진다. 버전을 고정하지 않고 `npx`로 실행하던 package 하나도 없어진다.
- 답의 질이 달라지는지는 재지 않았다. 불린 적이 없으므로 달라질 것이 없다고 본다.
- 다른 Mac에는 등록이 남는다. 그 Mac에서 다음 명령을 실행하면 지워진다.

  ```bash
  claude mcp remove sequential-thinking -s user
  ```

- 다시 필요하면 commit `531ed72`의 `user/shared/mcp/sequential-thinking/README.md`에 등록 명령이 있다.
