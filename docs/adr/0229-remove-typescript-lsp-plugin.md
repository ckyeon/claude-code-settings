# 0229 — 2026-12-31 plugin `typescript-lsp`를 지우고 template에서도 뺀다

plugin `typescript-lsp`의 선언을 지우고, 이 plugin을 켜던 `nodejs`와 `nextjs` template에서도 뺀다. 이 plugin이 실행하는 `typescript-language-server`가 이 기기에 없어서 동작하지 않고, type 오류는 Claude가 `tsc`를 실행해 찾고 있다. 사용자가 지우기로 했다.

- **쓰이지 않았다.** 남아 있는 세션 기록(2026-10-28부터 2026-12-30까지)에서 LSP(Language Server Protocol) tool은 이 plugin을 켠 프로젝트의 tool 목록에 86번 올랐지만 불린 적이 없다. 같은 기간에 `tsc`나 typecheck script를 실행한 Bash 호출은 500번이 넘는다.
- **공식 문서대로 설치해도 TypeScript 7에서는 시작하지 않는다.** [문서](https://code.claude.com/docs/en/plugins/code-intelligence)에 나오는 `npm install -g typescript-language-server typescript`를 2026-12-31에 임시 폴더에서 실행하니 server 6.1.0과 TypeScript 7.1.2가 설치됐다. 이 server가 쓰는 `tsserver.js`가 TypeScript 7에는 없다. 그래서 프로젝트에 TypeScript 6이나 5가 설치되어 있을 때만 시작했다.

`clangd-lsp`와 `cpp` template은 그대로 둔다. template에서만 켜는 plugin을 다루는 ADR 0007, 0062, 0078은 `typescript-lsp`를 예로 들었는데, 그 규칙은 `clangd-lsp`에 계속 적용된다. ADR 0206이 마지막으로 옮긴 이 plugin의 pin은 여기서 끝난다.

`apply-project-template` skill은 복사에 성공하면 설치할 plugin 목록이 나온다고 적고 있었다. `go`와 `python`에서는 전부터 맞지 않던 문장이고, 이제 목록은 `cpp`에서만 나온다. 목록이 없으면 설치 단계를 건너뛰라고 고쳤고, README의 적용 절차에도 같은 조건을 달았다.

## Considered Options

- **TypeScript 6을 함께 설치해 plugin을 쓰기**: server는 시작한다. 그러나 TypeScript 7을 쓰는 프로젝트에서는 결과가 그 프로젝트의 TypeScript를 반영하지 않는다고 server가 경고한다. 오류는 지금도 `tsc`로 찾고 있다.

## Consequences

- Claude가 파일을 고친 직후에 type 오류를 자동으로 받는 방법은 없다. 지금처럼 `tsc`를 실행해야 찾는다.
- 이미 이 template을 적용한 프로젝트의 `settings.json`에는 plugin을 켜는 설정이 남는다. 복사한 파일은 그 프로젝트의 것이라 이 repo의 변경이 닿지 않는다.
- TypeScript 7의 `tsc`에는 자체 language server가 들어 있다. 공식 plugin이 그 server를 쓰게 되면 다시 검토한다.
