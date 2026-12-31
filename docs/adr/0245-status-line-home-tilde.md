# 0245 — 2027-01-01 status line에서 홈 폴더를 `~`로 보여 준다

`user/shared/statusline-command.sh`가 홈 폴더를 `~`가 아니라 `\~`로 보여 주던 버그를 고친다. macOS의 bash 3.2는 큰따옴표 안의 `${cwd/#$HOME/\~}`에서 `\`를 지우지 않는다. `\`를 빼면 새 bash에서 `~`가 다시 홈 폴더의 경로로 펼쳐진다. [bash manual](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html)에 따르면 치환할 문자열도 tilde expansion을 거치기 때문이다. 그래서 `~`를 변수에 담아 넣는다.

bash 3.2에서 홈 폴더, 그 아래 폴더, 홈 폴더 밖의 폴더로 실행해 확인했다. 새 bash에서는 실행해 보지 않았다.
