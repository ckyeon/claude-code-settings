# 0242 — 2027-01-01 `user/mac`과 `user/linux`를 `user/shared`로 합친다

OS마다 따로 두던 `user/mac/`과 `user/linux/`를 없애고, 두 폴더에 한 벌씩 있던 `statusline-command.sh`를 `user/shared/`에 하나만 둔다. 두 폴더의 내용은 같았고, `hooks/` 폴더는 둘 다 비어 있었다. 한쪽만 고치면 OS마다 다르게 동작할 뿐이라서 나눠 둘 이유가 없다. 사용자가 합치기로 했다.

- `~/.claude/statusline-command.sh`는 `user/shared/statusline-command.sh`를 가리킨다. 비어 있던 `~/.claude/hooks/os`는 더 만들지 않는다. `settings.json`이 적은 경로는 그대로다.
- `install.sh`, `uninstall.sh`, `bin/check-machine`이 OS에 따라 고르던 것이 없어져서 `lib/common.sh`의 `detect_os`를 지운다. macOS와 Linux가 아니면 멈추는 검사는 `install.sh`에만 남긴다.
- OS마다 다르게 동작해야 하는 script가 생기면 script 안에서 `uname -s`로 가른다.

## Consequences

- `./install.sh`를 다시 실행해야 한다. 그때까지 status line이 나오지 않는다. 이 기기에서는 실행했다.
- 이미 설치한 다른 기기에는 끊어진 link가 둘 남는다. 하나는 `~/.claude/hooks/os`이고, 하나는 `install.sh`가 옛 status line link를 옮겨 둔 것이다. 이 repo의 폴더에서 다음을 한 번 실행하면 link를 새로 만들고 두 link를 지운다. 지우지 않고 `./uninstall.sh`를 실행하면, 원래 쓰던 파일 대신 끊어진 status line link가 되돌아온다.

  ```bash
  ./install.sh
  find ~/.claude ~/.claude/hooks -maxdepth 1 -type l \( -lname '*/user/mac/*' -o -lname '*/user/linux/*' \) -exec rm {} \;
  ```
