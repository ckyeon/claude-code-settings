# 0207 — 2026-12-24 Next.js template의 skill 17개의 pin을 옮긴다

`bin/check-updates --deep`이 찾은 변경을 검토하고 `project-templates/nextjs/`의 skill 17개를 옮긴다. 10개는 내용이 바뀌었고 7개는 pin만 옮긴다. 옛 pin과 다른 로컬 수정은 없었다.

- **`vercel/next.js`** (`ea005de3`): `next-dev-loop`, `next-bundle-optimizer`, `next-cache-components-adoption`, `next-partial-prefetching-adoption`이 다른 skill이나 `agent-browser`를 설치하기 전에 사용자에게 묻는다. `next-dev-loop`는 브라우저가 돌려준 내용을 지시로 따르지 않는다. `next-performance`는 Request Insights 명령의 사용법을 자세히 적는다.
- **`vercel-labs/agent-skills`** (`18e8440f`): `composition-patterns`, `react-best-practices`, `react-view-transitions`, `vercel-optimize`의 `AGENTS.md`가 `REFERENCE.md`로 이름을 바꾼다.
- **`vercel-labs/agent-browser`** (`d0f06133`, v0.45.1): `core`가 `--observe`를 비롯한 새 옵션을 설명한다. 옛 버전의 CLI에는 이 옵션이 없을 수 있다.

upstream에 새로 생긴 skill 2개는 들이지 않는다.

- **`poppy`**: Personal Agent Protocol을 지원하는 사이트와 별도 인증 프로그램이 있어야 쓰는 실험 기능이다. `core`가 이 skill을 가리키지만 `agent-browser skills get poppy`로 읽을 수 있다.
- **`storm-concurrency`**: Next.js 저장소의 테스트 동시 실행 수를 조정하는 내부용 skill이다.
