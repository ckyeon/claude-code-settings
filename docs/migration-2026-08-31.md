# 2026-08-31 회사 맥북 반납 — 개인 데이터 반출 기록과 복원 runbook

퇴사로 회사 맥북을 초기화·반납한다. 목표는 두 방향 모두다: **이어갈 개인 작업은 빠짐없이 가져가고, 회사 데이터는 가져가지 않는다.** 그중 최우선은 진행 중인 개인 프로젝트 4개(이 repo, LLM wiki, 다른 비공개 repo 2개)의 **작업 연속성**이고, 연속성의 주 수단은 각 repo 안의 문서다(§5 재개 지점) — 세션 아카이브는 보조 기록이다. 이 repo가 새 머신에서 가장 먼저 clone하는 부트스트랩 지점이므로 runbook을 여기에 둔다. 결정 기록은 [ADR 0024](adr/0024-notebook-migration-runbook.md), [ADR 0025](adr/0025-offboarding-revision.md), [ADR 0026](adr/0026-continuity-first.md).

분리 기준: 회사 **작업물**(회사 프로젝트의 세션·파일 편집 이력·프롬프트·plan)은 제외한다. 개인 세션 안에 회사 이름이 지나가듯 등장하는 것(예: 이 마이그레이션 세션의 디렉터리 목록)까지는 걷어내지 않는다 — 작업물과 언급을 구분한다.

## 1. 반납 전에 끝낸 정리

| repo | remote | 정리 내용 |
|---|---|---|
| claude-code-settings | github.com/ckyeon/claude-code-settings | ADR 0023 + `user/shared/mcp/linear/` 커밋. **settings.json 미커밋 수정분은 폐기** (§6) |
| LLM wiki | 비공개 | 아직 정리하지 않은 원문 자료 10개를 작업 브랜치에 커밋·푸시 |
| 비공개 repo A | 비공개 | main 푸시 + 로컬 전용 브랜치 2개 푸시 |
| mattpocock-skills | github.com/ckyeon/mattpocock-skills | 미커밋 없음. 설치 산출물 `.agents/`·`skills-lock.json`은 삭제 — 필요하면 `setup-matt-pocock-skills` 스킬로 재생성 |
| 비공개 repo B | 비공개 | clean, 전 브랜치 푸시됨. 정리 불필요 |

## 2. 백업 아카이브 — 반납 **직전에** 실행

repo에 안 담기는 Claude Code 로컬 상태 중 **개인 것만** 골라 묶는다. 한 줄 tar로는 안 되고(회사 기록이 `history.jsonl` 줄 단위, `plans/` 파일 단위로 섞여 있다) staging을 거친다:

```bash
STAGE=$(mktemp -d) && mkdir -p "$STAGE/.claude"

# 세션 기록: 회사 프로젝트 디렉터리 제외
rsync -a --exclude='-Users-ckyeon-workspace-<회사 폴더>*' ~/.claude/projects "$STAGE/.claude/"

# 프롬프트 히스토리: 회사 세션 줄 제거 (2026-08-31 기준 4,394줄 중 3,542줄이 회사 세션)
grep -v 'workspace/<회사 폴더>' ~/.claude/history.jsonl > "$STAGE/.claude/history.jsonl"

# plan: 회사 이름을 언급한 파일 제거
cp -R ~/.claude/plans "$STAGE/.claude/plans"
grep -El '<회사 이름>|<회사 GitHub 조직>' "$STAGE/.claude/plans"/* 2>/dev/null | tr '\n' '\0' | xargs -0 rm -f

tar czf ~/claude-backup-$(date +%F).tgz -C "$STAGE" .claude && rm -rf "$STAGE"

# 검증: 아카이브 안에 회사 경로가 없어야 한다
tar tzf ~/claude-backup-$(date +%F).tgz | grep -i '<회사 이름>' && echo "FAIL: company data leaked" || echo "OK"
```

이 절차는 2026-08-31에 리허설로 검증했고, 같은 날 본 실행으로 `~/claude-backup-2026-08-31.tgz`(64M)를 만들었다. 아카이브 암호화는 생략하기로 결정했다(2026-08-31, ADR 0028). 근거: 흔한 토큰 형식(Anthropic·GitHub·AWS 키, private key, Slack 토큰) 스캔에서 본인 자격증명 0건 — 유일한 매치는 subagent가 읽어온 외부 README에 제3자가 흘린 GitHub PAT였다. 외장 디스크 사본까지 두면 더 좋다.

## 3. git repo 없는 디렉터리 — 반출하지 않기로 결정 (2026-08-31)

디렉터리 4곳(강의 영상 3.9G, 자료 폴더 2개 840M과 151M, DB 도구 설정 3.4M)은 **가져가지 않는다** — 진행 중인 작업이 아니라 자료 보관이고, 필요해지면 재다운로드·재구성이 가능한 수준이라 판단했다. 이 결정으로 DB 도구 설정 안에서 개인 것과 회사 것을 가르는 문제도 함께 없어진다. Desktop·Documents·사진·브라우저 데이터 등 workspace 밖 개인 파일은 이 runbook 범위 밖이다 — 따로 챙길 것.

## 4. 새 맥 복원 절차

1. 새 맥의 username은 `ckyeon`으로 만든다 (4단계 세션 resume의 전제). Claude Code 설치 후 **개인 계정으로** 로그인 — 회사 계정은 퇴사로 소멸하며, 거기 묶인 claude.ai 대화 이력·커넥터·구독은 반출 불가로 간주한다.
2. 이 repo를 clone:
   ```bash
   mkdir -p ~/workspace && git clone https://github.com/ckyeon/claude-code-settings ~/workspace/claude-code-settings
   ```
3. `./install.sh` 실행 — `~/.claude/`의 CLAUDE.md·settings.json·agents·commands·skills·rules·output-styles·hooks·statusline 2종을 이 repo로 향하는 symlink로 구성한다. 실행 전 기존 `~/.claude/` 내용을 백업하니 안내를 읽고 진행.
4. 백업 아카이브 복원 — 아카이브에는 `.claude/projects`·`history.jsonl`·`plans`만 들어 있으므로 그대로 풀면 된다:
   ```bash
   cd ~ && tar xzf claude-backup-<날짜>.tgz
   ```
   세션 resume은 **username(`ckyeon`)과 프로젝트 경로(`/Users/ckyeon/workspace/...`)가 이전과 같아야** 작동한다 — `~/.claude/projects/`의 디렉터리 이름이 절대 경로에서 나오기 때문.
5. `install.sh`가 출력하는 리마인더대로 plugin과 MCP를 재등록:
   - `/plugin marketplace add ...` → `/plugin install ...`
   - `claude mcp add ...` — 정확한 명령은 `user/shared/mcp/*/README.md`에 있다.
6. 나머지 repo clone: §1의 표에 있는 비공개 repo 3개와 `mattpocock-skills`.

git identity, `gh auth login`, SSH 키, MCP OAuth(linear 등) 같은 인증·키 재설정은 필요해질 때 그때그때 직접 한다 — runbook이 관리하지 않는다.

## 5. 프로젝트별 재개 지점 (2026-08-31 기준)

연속성의 원본. 세션을 열어보지 않아도 여기서 바로 이어갈 수 있다.

- **LLM wiki**: 열린 PR 하나가 리뷰와 머지를 기다린다. 다음 작업은 그 repo의 index 문서에 있는 백로그가 원본이다. **자동 유지보수 routine은 개인 claude.ai 계정에 있어 퇴사와 무관하게 계속 돈다.** 재생성이 필요해지면: 절차 원본은 repo의 스킬이므로, 스킬을 가리키는 얇은 프롬프트로 routine만 다시 만들면 된다.
- **비공개 repo A**: 심사를 기다리는 항목이 있고, 원본은 그 repo의 문서다. §1에서 푸시한 로컬 전용 브랜치 2개는 근거 보존용이라 머지 대상이 아니다.
- **비공개 repo B**: 계획 문서의 리뷰는 머지까지 끝났고 코드는 시작하지 않았다. 계획 문서의 마일스톤 완료 기준에서 재개한다.
- **claude-code-settings** — 진행형. 이 runbook과 ADR들이 마지막 작업.

## 6. 가져가지 않는 것

**회사 데이터라서 (의도적으로 두고 간다):**

- `~/.claude/projects/-Users-ckyeon-workspace-<회사 폴더>*`: 회사 세션 전부.
- `~/.claude/file-history/` — 세션 UUID 단위라 회사 파일 편집 내용이 분리 불가로 섞여 있다. 개인 세션 rewind를 포기하고 통째로 제외.
- `~/.claude.json` — 회사 프로젝트 항목과 머신 로컬 상태 혼재. MCP는 §4-5로 재등록하고, 프로젝트 신뢰는 새 맥에서 처음 열 때 다시 수락하면 된다.
- `~/.claude/history.jsonl`의 회사 줄(81%), `~/.claude/plans/`의 회사 관련 plan 1개 — §2 스크립트가 걸러낸다.
- `~/.ssh`의 회사 서버 키, DB 도구 설정의 회사 DB 데이터소스.
- 회사 저장소 인수인계는 **완료** (2026-08-31 확인).

**개인 설정이지만 폐기하기로 한 것:**

- **`user/shared/settings.json` 미커밋 수정분** (2026-08-31 사용자 결정). 개인 선호와 회사 autoMode 설정이 섞여 있었다. 새 맥에서 필요하면 `/config`로 재설정할 항목: `model: claude-fable-5[1m]`, `language: Korean`, `effortLevel: xhigh`, `voice: {enabled, mode: hold}`, `agentPushNotifEnabled: true`.
- `~/.claude/plugins/` (477M), `cache/`, `jobs/`, `shell-snapshots/`, `paste-cache/`, `daemon*`, `telemetry/` — 재설치·재생성되는 상태.
- Keychain의 로그인 토큰 — 재로그인으로 대체.

## 7. 복원 완료 (2026-09-01)

새 맥북에서 §4 절차를 전부 실행했다. 계획과 달랐던 지점만 기록한다:

- **§4-4 아카이브 복원**: `tar xzf`를 홈에 그대로 풀지 않고 staging에서 병합했다 — 새 맥에서 이미 생긴 당일 `history.jsonl`(복원 세션 자신의 기록)을 아카이브가 덮어쓰기 때문. 아카이브 861줄 + 당일 11줄 = 872줄로 병합, projects는 UUID 충돌 없음을 확인 후 rsync 병합.
- **§4-5 MCP**: `uvx`/`npx`가 새 맥에 없어 `brew install uv node`가 선행됐다. context7은 업스트림이 공식 헤더명을 `X-Context7-API-Key`로 바꿔 README에 반영했고(ADR 0031), github은 PAT scope를 업스트림에서 확인해 문서화했다(ADR 0034) — 다음 머신은 이 README들만 보면 된다.
- **§6 settings.json**: 폐기했던 개인 선호를 `/config` 재설정 대신 repo의 `user/shared/settings.json`에 병합·커밋했다(ADR 0032) — 다음 머신부터는 `install.sh`만으로 복원된다.
- **§5 재개 지점 검증**: LLM wiki의 PR은 그대로 열려 있고 자동 유지보수 routine은 예측대로 계속 돌았다. 비공개 repo A와 B의 재개 지점도 그대로 있다.

아카이브 원본과 사본은 사용자가 따로 보관한다. 이 문서는 이것으로 종결.
