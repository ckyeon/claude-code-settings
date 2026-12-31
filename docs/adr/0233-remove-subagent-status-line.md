# 0233 — 2026-12-31 subagent status line 설정과 script를 지운다

`user/shared/settings.json`의 `subagentStatusLine`과, `user/mac`과 `user/linux`에 한 벌씩 있던 `subagent-statusline.sh`를 지운다. 이 script는 subagent의 이름과 경과 시간을 틀리게 보여 주고, 설정은 앞으로 없어질 예정이다. 지우면 나오는 Claude Code의 기본 행이 같은 정보를 바르게 보여 준다. ADR 0013의 결정이 여기서 끝난다. ADR 0015에서는 `statusline-command.sh` 부분만 계속 유효하다.

## 확인한 것

임시 설정 폴더에서 Claude Code 2.1.358을 띄우고, API server를 흉내 낸 프로그램으로 subagent를 하나 실행해 화면을 견주었다.

| 설정 | subagent 행 |
|---|---|
| 있음 | `◯ ● running  unnamed  140 tokens  -29948604231m 11s` |
| 없음 | `◯ general-purpose  probe agent  10s · ↑ 140 tokens` |

- **설정은 아직 동작한다.** [changelog](https://code.claude.com/docs/en/changelog)는 2.1.323에서 이 설정을 없앴다고 적지만, 2.1.358은 script를 실행하고 그 출력으로 기본 행을 덮어쓴다. 시작할 때는 이 설정이 앞으로 나올 버전에서 동작을 멈춘다고 알린다.
- **이름이 틀리다.** Claude Code는 agent에 이름을 붙였을 때만 `name`을 넘기고, script는 그 값이 없으면 `unnamed`라고 적는다. 2026-12-01 이후 이 기기의 세션 기록에 있는 Agent 호출 344번에는 모두 이름이 없다.
- **경과 시간이 틀리다.** `startTime`은 millisecond 단위인데 script는 초로 읽는다. ADR 0015가 다루지 않고 남긴 의문이 실제 결함이었다.

## Considered Options

- **script를 고쳐서 남긴다.** 이름을 `label`에서 읽고 `startTime`을 1000으로 나누면 된다. 그래도 기본 행과 같은 정보를 보여 줄 뿐이고, 설정이 없어지면 다시 지워야 한다.

## Consequences

- 시작할 때 나오던 안내가 사라진다.
- 이미 설치한 기기에는 가리키는 파일이 없는 link `~/.claude/subagent-statusline.sh`가 남는다. `install.sh`, `uninstall.sh`, `bin/check-machine`은 `list_owned_links`에 있는 항목만 다루므로 이 link를 지우지도 알리지도 않는다. 임시 HOME에서 셋을 돌려 확인했다. 기기마다 한 번 지운다.

  ```bash
  [ -L ~/.claude/subagent-statusline.sh ] && [ ! -e ~/.claude/subagent-statusline.sh ] && rm ~/.claude/subagent-statusline.sh
  ```

- `evals/run.py`의 `MIRROR_ENTRIES`는 `list_owned_links`를 따로 적은 목록이라(ADR 0089) 같은 항목을 뺐다.
