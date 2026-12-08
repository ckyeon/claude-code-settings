# 0174 — 2026-12-08 scaffolder가 늦게 필요해질 때와 건의를 지우기 전의 확인을 한 문장씩 적음

ADR 0172의 시험에서 나온 finding 가운데 문장 하나로 고칠 수 있는 둘을 고쳤다.

- **F3.** `apply-project-template` 3단계는 scaffolder를 template보다 먼저 돌리라고만 했다. template을 적용한 다음에 사용자가 scaffolder를 요청하면 create-next-app은 실행을 거부하고, HyperFrames는 commit하지 않은 template의 `CLAUDE.md`를 덮어쓴다. 그다음 할 일은 적혀 있지 않았다. 이제 `CLAUDE.md`나 `.claude/`가 이미 있는데 scaffolder가 필요해졌으면 돌리기 전에 멈추고 사용자에게 묻는다.
- **F6.** `CLAUDE.md`의 "Process suggestions" 4단계는 건의 파일을 지우기 전에 그 파일을 `이어서:`로 가리키는 건의를 찾지 않았다. 1단계에서 inbox를 읽은 뒤에 다른 세션이 이어 쓴 건의가 오면, 그 건의는 이미 지운 파일을 가리킨 채 남는다. inbox는 gitignore 대상이라 지운 건의의 내용은 어디에도 남지 않는다. 이제 지우기 전에 `bin/suggest-setting --list`로 확인하고, 이어 쓴 건의가 있으면 함께 처리한다.

`bin/suggest-setting --list`가 없는 파일을 가리키는 `이어서:` 줄을 표시하게 하는 방법도 있었다. 지우는 쪽에서 확인하면 문장 하나로 같은 결과를 얻으므로 그쪽을 골랐다.
