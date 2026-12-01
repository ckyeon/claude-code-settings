# 0164 — 지식 저장소 두 곳을 환경 변수로 가리키는 user scope rule을 둔다

어느 프로젝트의 세션에서든 사용자의 LLM wiki와 Zettelkasten을 찾아볼 수 있게 `user/shared/rules/knowledge-bases.md`를 더했다. 경로는 기기마다 환경 변수 `LLM_WIKI_DIR`, `ZETTELKASTEN_DIR`로 정하고, 이 repo에는 변수 이름만 둔다.

## 배경

AI Hero의 글 "The Home Repo Pattern"을 검토하다 나온 결정이다. Home Repo는 skill, AGENTS.md, 공유 문서를 repo 하나에 모으고 다른 repo는 한 줄짜리 pointer로 가리키는 패턴이다. 세션은 그 repo에서 시작한다.

Home Repo는 만들지 않았다. 이유는 넷이다.

- 그 패턴이 푸는 문제는 repo마다 생긴 skill 사본이 서로 달라지는 것이다. 이 기기에서는 skill이 이 repo에 하나만 있고 symlink로 모든 세션에 들어간다.
- `~/workspace`의 repo들은 서로 독립이다. 다른 repo를 가리키는 repo는 하나뿐이고, 그 repo는 가리키는 경로를 자기 노트에 적는다.
- `~/infra`에서 확인한 repo 사이의 연결은 서버 repo와 서비스 repo 사이의 하나다. 서버 repo의 `CLAUDE.md`가 이미 그 pointer를 담고 있다.
- Home Repo의 pointer는 그 repo에서 시작한 세션에만 보인다. 남은 세션 기록을 세어 보면 세션은 대부분 각 프로젝트 안에서 시작한다.

`~/infra`와 `~/workspace`를 그대로 Home Repo로 만드는 안도 따져 보았다. 상위 디렉터리의 `CLAUDE.md`가 그 아래 모든 세션에 로드되고, 새 폴더가 상위 repo의 work tree 안에 들어가 `suggest-project-template.py`가 새 프로젝트를 알아보지 못한다. 그래서 이 안은 버렸다.

## 결정

- **user scope rule로 둔다.** 지식 저장소는 어느 세션에서든 필요하므로, Home Repo가 아니라 모든 세션에 로드되는 rule에 pointer를 둔다. pointer마다 언제 찾아볼지를 적는다.
- **경로는 환경 변수로 받는다.** 이 repo는 public이라 private 저장소의 경로를 적지 않는다. 저장소는 기기마다 있을 수도 없을 수도 있으므로, 변수가 비었으면 Claude가 그 저장소를 건너뛴다. 셸 환경 변수로 값을 받는 방식은 `transcribe` skill의 `GEMINI_TRANSCRIBE_API_KEY`가 먼저 썼다. `README.md` § "Scope"에 선언 항목으로 넣고 설정 방법을 적었다.
- **다른 세션에서는 읽기만 한다.** LLM wiki는 사용자가 고른 자료만 들이는 수집 절차를 자기 `CLAUDE.md`에 두고 있다. Zettelkasten은 사용자가 직접 쓰는 노트다. 더하거나 고칠 내용은 사용자에게 알리고, 그 저장소에서 시작한 세션에 맡긴다.

## 검증

이 기기의 `~/.zshrc`에 두 변수를 넣었다. 새 interactive zsh에서 두 변수가 모두 있는 디렉터리를 가리키는 것을 확인했다. Claude Code의 Bash tool이 `~/.zshrc`에서 export한 변수를 읽는다는 것은 기존 변수 `WHISPER_MODEL`로 확인했다.

빈 임시 디렉터리에서 `claude -p --permission-mode auto`로 새 세션을 띄워, 전에 LLM wiki에 정리해 둔 자료가 있는지 물었다. 세션은 두 변수에서 경로를 읽었고, rule대로 wiki의 `CLAUDE.md`부터 읽고 아무것도 고치지 않았다. `-p` 실행에서는 working directory 밖을 처음 읽을 때 나오는 확인이 뜨지 않으므로, interactive 세션에서 그 확인을 거치는 흐름은 확인하지 않았다.

## Consequences

- 새 기기에서는 README대로 변수를 설정해야 rule이 동작한다. `bin/check-machine`은 이 변수를 검사하지 않는다.
- auto mode에서 working directory 밖을 처음 읽을 때 나오는 확인에서 "No, and block"을 고르면 `permissions.blockReadsOutsideWorkingDirectories`가 켜지고 rule이 동작하지 않는다.
- 여러 영역을 오가는 계획 세션이 반복되거나 그런 세션에만 둘 내용이 생기면, 그때 Home Repo를 다시 검토한다.
- 그때 auto memory도 함께 정한다. auto memory 폴더는 세션을 시작한 git repo로 정해지므로, Home Repo에서 하위 repo를 구현하면 배운 것이 Home Repo의 memory에 쌓인다. 하위 repo에서 따로 시작한 세션에 구현을 맡기면 이 문제가 생기지 않는다. `/cd`로 옮기면 settings와 hooks는 바뀌지만 memory 폴더도 바뀌는지는 문서에 없으므로, 옮긴 뒤 `/memory`로 확인해야 한다. `autoMemoryDirectory`는 모든 프로젝트의 memory를 하나로 합치므로 해결책이 되지 않는다.
