# 0219 — 2026-12-31 nextjs template에서 skill 17개를 뺀다

`project-templates/nextjs/.claude/skills/`의 skill 17개를 모두 지운다. template에는 `CLAUDE.md`와 `.claude/settings.json`, `.gitignore.snippet`이 남는다. skill을 부르라는 `CLAUDE.md`의 마지막 줄도 뺀다. 17개를 들이고 pin을 옮긴 ADR 0055, 0063, 0165, 0207의 결정이 여기서 끝난다.

- **쓰이지 않았다.** 이 template을 적용한 프로젝트의 세션에서 17개는 skill 목록에 86번 올랐지만, 부르거나 파일을 읽은 일이 없다. 같은 세션들은 Next.js package에 들어 있는 `node_modules/next/dist/docs`를 59번 열었다.
- **Next.js가 같은 일을 직접 한다.** [공식 문서](https://nextjs.org/docs/app/guides/ai-agents)에 따르면 Next.js 16.2부터 설치한 버전에 맞는 문서가 package에 들어 있고, `next dev`가 `AGENTS.md`에 그 위치를 적는다. 같은 문서는 이 방식의 통과율이 100%이고 skill 방식은 최대 79%였다는 Vercel의 비교를 인용한다. 2026-12-31에 확인했다. `apply-project-template`은 `AGENTS.md`를 template의 `CLAUDE.md`가 불러오게 한다.
- **유지 비용이 크다.** 파일이 300개를 넘고, 2026-09-01 이후 pin을 옮기는 commit 15건이 이 파일들을 고쳤다.

## Considered Options

- **몇 개만 골라 남기기**: 어느 것이 쓰일지 고를 근거가 없다. 6개는 이 기기에 없는 `agent-browser`나 `vercel` CLI가 있어야 동작한다.

## Consequences

- 이미 이 template을 적용한 프로젝트에는 사본이 있으므로 영향이 없다.
- 배포나 화면 전환처럼 특정 skill이 필요해지면 그 프로젝트에만 설치한다.
- skill이 든 template이 없어졌다. `bin/check-integrity`의 template skill 검사는 남겨 둔다.
