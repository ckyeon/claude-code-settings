# 0196 — 2026-12-23 cloud 세션에는 setup script로 지시문 원본을 복사한다

ADR 0189가 남긴 실험을 했고, cloud environment의 setup script가 이 repo를 clone해 전역 `CLAUDE.md`와 `korean-writing`, `status-file` rule을 `~/.claude/`에 복사하게 했다. 세 파일을 `CLAUDE.md` 하나로 합치기로 한 ADR 0189의 결정을 바꾼다. `rules/`도 읽히므로 합친 사본을 따로 만들 이유가 없다.

## 실험

2026-12-23에 시험용 environment와 repo를 연결하지 않은 Project 하나로 한 번 확인했다. setup script가 파일마다 다른 코드를 적어 두고, coordinator와 thread가 도구를 쓰지 않고 어떤 코드를 말하는지 보았다.

| 확인할 것 | 결과 |
|---|---|
| thread가 `~/.claude/CLAUDE.md`를 읽는지 | 읽는다 |
| thread가 `~/.claude/rules/`와 `~/.claude/skills/`를 읽는지 | 둘 다 읽는다 |
| 연결하지 않은 public repo를 setup script에서 `git clone`할 수 있는지 | 할 수 있다. network 접근은 기본값 **Limited**로 안내했다 |
| coordinator가 읽는지 | 코드가 없다고 답했다. environment를 고른 뒤 coordinator를 재시작하고 물었는지는 확인하지 못했다 |

## 결정

- 붙여 넣는 `cloud/environment-setup.sh`는 clone과 실행만 하고, 무엇을 복사할지는 repo의 `cloud/install.sh`가 정한다. 규칙이나 복사할 목록이 바뀌어도 다시 붙여 넣지 않는다.
- clone이나 복사에 실패하면 그 사실을 사용자에게 알리라는 `CLAUDE.md`를 쓰고 exit code 0으로 끝낸다. 세션은 시작되고, 지시문이 빠진 것도 드러난다.
- `cloud/install.sh`는 `~/.claude`의 대상이 symlink이면 거부한다. 기기에서 잘못 실행해도 `install.sh`가 건 링크를 건드리지 않는다.
- coordinator에는 따로 넣지 않는다. 필요한 규칙이 생기면 그 Project의 Project instructions에 적는다.
- skill, hook, plugin, `settings.json`은 넣지 않는다. skill은 읽히는 것을 확인했지만, ADR 0189대로 필요해질 때 정한다.

## Considered Options

- **세 파일을 합쳐 script에 직접 적기**: 규칙을 고칠 때마다 사본을 고치고 다시 붙여 넣어야 한다.
- **Project instructions에만 적기**: coordinator에도 닿지만 Project마다 사본이 생기고, Project 밖의 cloud 세션에는 닿지 않는다.
- **cloud에서 `install.sh` 돌리기**: `settings.json`의 hook이 기기의 절대 경로를 가리켜 cloud에서 맞지 않는다.

## Consequences

- environment가 약 이틀 동안 cache되므로, push한 규칙이 새 세션에 늦게 닿을 수 있다. script를 한 글자라도 고치면 바로 다시 만들어진다.
- cloud 세션은 이 repo `main`의 내용을 그대로 지시문으로 읽는다.
