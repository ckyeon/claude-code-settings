# 0189 — 2026-12-18 재현의 범위를 cloud 세션까지 넓히고, 전달 방법은 실험 뒤 정한다

Claude Code 밖의 surface가 늘면서 이 repo가 기기의 Claude Code만 다루는 것이 맞는지 다시 따졌다. claude.ai/code의 Claude Project가 coordinator와 thread로 일하고, Claude Duet이 새로 나왔다. `/grill-with-docs`로 범위를 다시 정했다. 근거는 `docs/research/claude-surfaces-user-settings.md`다.

## 결정

- **목적은 재현 그대로다.** 재현의 정의를 "새 기기나 cloud 세션에서 이 repo와 그 안의 문서만으로 같은 Claude Code 환경을 만드는 일"로 넓혔다. cloud 세션은 매번 repo를 새로 clone해서 시작하므로, 세션 하나가 새 기기 하나와 같은 처지다. surface 사이의 역할 분담 같은 협업 방식은 지금처럼 규칙 파일로 두고, 목적에 더하지 않았다.
- **용어**: 사용자가 Claude를 쓰는 곳 가운데 설정이 따로 적용되는 단위를 surface라고 부른다. Claude Code 문서도 같은 말을 쓴다. Claude Project 안의 coordinator와 thread는 역할이라고 부른다. "agent"는 Herdr fleet과 Hermes 문서에서 이미 다른 뜻으로 쓰이므로 용어로 쓰지 않는다. 같은 이유로 `GLOSSARY.md`의 "Agent 사이의 맥락" 절을 "세션 사이의 맥락"으로 바꿨다.
- **대상 surface**는 기기의 Claude Code, claude.ai 대화, claude.ai/code의 Claude Project, Claude Duet이다. Codex는 ADR 0074대로 범위 밖이고, Hermes도 다루지 않는다.
- **풀 문제**는 Project의 cloud thread에 사용자 설정이 닿지 않는 것이다. Claude Code 문서는 "Cloud threads don't pick up anything from the Claude Code setup on your own machine."이라고 적는다. 사용자의 컴퓨터에서 도는 thread는 그 기기의 `~/.claude`를 쓰므로 해당하지 않는다.
- **1차로 cloud에 넣을 것**은 지시문이다. 전역 `CLAUDE.md`와 `korean-writing`, `status-file` rule을 `~/.claude/CLAUDE.md` 하나로 합친다. cloud 세션이 읽는다고 문서에 적힌 사용자 파일은 이것 하나뿐이다. `knowledge-bases` rule은 cloud에 지식 저장소가 없어서 뺐다. skill, hook, plugin은 필요해지면 따로 정한다.
- **전달 방법은 실험 뒤 정한다.** 후보는 personal environment의 setup script와 Project instructions다. setup script가 쓴 파일을 Project thread와 coordinator가 읽는지는 문서에 없다. cloud 세션 몇 개로 확인한 다음 새 ADR로 정한다.
- **Claude Duet**은 claude.ai 계정의 memory, skill, connector를 쓴다. 그래서 `claude-ai/skills/`의 skill은 따로 할 일 없이 Duet에도 닿는다. Duet 자체의 "Rules and instructions" 설정은 묻지 않고 해도 되는 단계를 정하는 승인 규칙이라서, README의 범위 밖 목록에 두었다.
- **repo 이름**은 `claude-code-settings`로 둔다. Projects 출시 글이 "each thread is a Claude Code cloud session"이라고 적듯이, 새로 다룰 대상도 Claude Code다. chat과 Duet 쪽에 두는 것은 Claude Code 설정의 사본이거나 Claude Code로 동기화되는 skill뿐이다.

## Considered Options

- **repo 이름을 바꾸기**: local 디렉터리 이름을 바꾸면 `~/.claude`에서 repo를 가리키는 symlink 11개가 끊어지고, 경로를 key로 쓰는 auto memory도 연결이 끊긴다. 이름이 틀린 정도가 그 비용을 치를 만큼 크지 않다.
- **목적에 surface 사이의 협업 설계를 더하기**: 항목마다 재현되는지 예, 아니오로 가르는 지금의 기준 말고 판단 기준이 하나 더 생긴다. 협업 방식도 결국 각 surface에 넣는 설정으로 남는다.
- **cloud에서 이 repo를 clone하고 `install.sh`를 돌리기**: session에 연결하지 않은 repo는 public이어도 archive 요청이 403을 받고, `git clone`이 되는지는 문서에 없다. 사용자 `settings.json`의 hook은 Mac의 절대 경로를 가리키므로, cloud에서 읽히면 오류를 낸다. 문서가 보장하는 길은 `raw.githubusercontent.com`에서 파일을 하나씩 받는 것이다.
- **Codex까지 넣기**: 설정 형식과 위치가 달라서 구조를 크게 바꿔야 한다.

## Consequences

- README와 `CLAUDE.md`의 Scope 절이 cloud 세션을 대상에 넣었지만, cloud 세션에 닿는 항목은 아직 없다.
- 실험이 확인할 것은 넷이다. setup script가 쓴 `~/.claude/CLAUDE.md`를 Project thread가 읽는지, coordinator가 읽는지, 같은 방법으로 쓴 `rules/`와 `skills/`가 읽히는지, 연결하지 않은 public repo를 `git clone`할 수 있는지다.
