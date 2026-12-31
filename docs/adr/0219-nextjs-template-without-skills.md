# 0219 — 2026-12-31 nextjs template에서 skill 17개를 뺀다

`project-templates/nextjs/.claude/skills/`의 skill 17개를 모두 지운다. template에는 `CLAUDE.md`와 `.claude/settings.json`, `.gitignore.snippet`이 남는다. skill이 저절로 불린다고 알리던 `CLAUDE.md`의 마지막 줄(ADR 0167)도 뺀다. 이 skill들을 들인 ADR 0009, 0055, 0145, 0165, `core`와 `dogfood`의 추적 기준을 정한 ADR 0067, 마지막으로 pin을 옮긴 ADR 0207의 결정이 여기서 끝난다.

- **쓰이지 않았다.** 2026-12-08에 이 template을 적용한 프로젝트의 일주일치 세션에서 17개는 skill 목록에 85번 올랐지만, 부르거나 파일을 읽은 일이 없다. 같은 세션들은 Next.js package에 들어 있는 `node_modules/next/dist/docs`를 58번 열었다. 그 전에는 2026년 5월에 다른 프로젝트에서 `deploy-to-vercel`을 7번 부른 기록이 있다.
- **Next.js 지식은 package에 든 문서가 대신한다.** [공식 문서](https://nextjs.org/docs/app/guides/ai-agents)에 따르면 Next.js 16.2부터 설치한 버전에 맞는 문서가 package에 들어 있고, 16.5부터는 `next dev`가 기본으로 `AGENTS.md`에 그 위치를 적는다. 같은 문서는 이 방식의 통과율이 100%이고 지식을 담은 skill은 최대 79%였다는 Vercel의 비교를 인용한다. 2026-12-31에 확인했다. 적용할 때 `AGENTS.md`가 있으면 `apply-project-template`이 template의 `CLAUDE.md`에서 그 파일을 불러오게 한다.
- **작업 절차를 담은 skill은 필요한 프로젝트에만 설치한다.** 같은 문서는 여러 단계로 된 작업에는 skill을 권하고, 지운 17개 가운데 7개가 거기에 나온다. 위의 12월 세션에서는 하나도 불리지 않았으므로 미리 넣어 두지 않는다.
- **유지 비용이 크다.** 파일이 300개를 넘고, 2026-09-01 이후 pin을 옮기는 commit 14건이 이 파일들을 고쳤다.

## Considered Options

- **몇 개만 골라 남기기**: 어느 것이 쓰일지 고를 근거가 없다. 6개는 이 기기에 없는 `agent-browser`나 `vercel` CLI가 있어야 동작한다.

## Consequences

- 이미 이 template을 적용한 프로젝트에는 사본이 있으므로 영향이 없다.
- 배포나 화면 전환처럼 특정 skill이 필요해지면 그 프로젝트에만 설치한다. Next.js 문서에 나오는 7개는 `npx skills add vercel/next.js --skill <이름>`으로 설치한다.
- skill이 든 template이 없어졌다. `bin/check-integrity`의 template skill 검사는 남겨 둔다.
