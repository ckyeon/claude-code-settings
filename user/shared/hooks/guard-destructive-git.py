#!/usr/bin/env python3
"""commit하지 않은 작업을 한 번에 지우는 git 명령을 PreToolUse에서 막는다.

stdin으로 Bash tool의 입력 JSON을 받고, 막을 명령이면 permissionDecision이 deny인 JSON을 낸다.
막지 않을 때는 아무것도 내지 않는다. 명령 문자열을 읽고, 되돌릴 경로가 폴더인지만 디스크에서 확인한다.
git은 실행하지 않으므로 그 경로에 잃을 변경이 있는지는 확인하지 않는다.

막는 것:
  - `git reset --hard`, `git clean -f`: 언제나 넓게 지운다.
  - `git checkout`, `git restore`로 되돌리는 경로가 폴더나 glob이라 여러 파일에 걸치는 경우. commit을 적었어도 막는다.
  - commit을 적지 않고 되돌리는데 `$(...)`나 `{a,b}`처럼 어느 파일인지 이름으로 드러나지 않는 경우.
  - `git checkout --force`: 지역 변경을 덮어쓰고 branch를 옮긴다.

막지 않는 것: `git restore <파일> <파일>`이나 `git checkout HEAD -- <파일>`처럼 파일 이름을 하나씩 적은 명령, branch 이동,
`git checkout -b`, 그리고 `git restore --staged`처럼 index만 되돌리고 작업 트리는 건드리지 않는 명령.
`git restore`는 위치 인자가 언제나 경로이므로 `--` 없이 파일 하나만 적어도 경로로 본다.
뮤테이션 검사처럼 고쳤다가 되돌리는 작업은 이 좁은 형태로 쓴다.

상대 경로는 세션의 cwd에서 찾는다. 명령에 `cd <폴더>`나 `git -C <폴더>`가 있으면 그 폴더에서 먼저 찾고, 거기 없으면
옮기기 전 폴더에서 찾는다. 같은 명령에서 `F=<경로>`로 정한 변수는 값으로 바꿔 읽는다.

한계: 셸 스크립트 파일을 만들어 그 안에서 실행하면 실행하는 순간에는 명령 문자열이 보이지 않는다.
다만 그 파일을 만드는 heredoc은 Bash tool을 지나므로 만드는 자리에서 걸린다.
디스크에서 찾지 못한 경로는 파일로 본다. 그래서 `cd "$(...)"`처럼 어디로 옮기는지 명령만 보고 알 수 없으면,
옮겨 간 곳의 폴더를 `/` 없이 적어도 막지 않는다.
`\\`로 이은 다음 줄에 적은 경로는 읽지 않는다. commit을 적지 않았으면 막고, 적었으면 다음 줄의 폴더를 놓친다.
"""

from __future__ import annotations

import json
import os
import re
import shlex
import string
import sys

_SPLIT = re.compile(r"[\n;]|&&|\|\||\|")
"""명령 문자열을 검사 단위로 나누는 구분자"""
_GLOB = re.compile(r"[*?\[]")
_REF = re.compile(r"^[\w./@^~-]+$")
"""되돌릴 commit으로 볼 수 있는 인자. branch 이름, HEAD, SHA, origin/main 등이다"""
_NOT_A_NAME = re.compile(r"^:|[`${\\]|[)\"']$")
"""파일 이름으로 읽을 수 없는 경로. `:/src` 같은 pathspec magic, 셸이 풀어 쓰는 `$(...)`와 `{a,b}`, 다음 줄로 이어지는 `\\`,
잘려서 남은 괄호나 따옴표다"""
_ASSIGNMENT = re.compile(r"\w+=\S*$")
"""변수에 낱말 하나를 넣는 인자. 낱말이 여럿인 값은 셸이 나눌 수 있어, 모르는 값으로 둔다"""

_NAME_FILES = (
    "되돌릴 파일의 이름을 하나씩 적는다. 한 명령에 여러 개를 적어도 된다: `git restore <파일> <파일>`\n"
    "바뀐 파일은 `git diff --name-only`로 본다. 남길 변경이 있으면 먼저 commit한다."
)
_COMMIT_FIRST = (
    "남길 변경이 있으면 먼저 commit한다. 버릴 변경은 파일 이름을 하나씩 적어 되돌린다: `git restore <파일> <파일>`\n"
    "다른 commit으로 옮기려면 그 뒤에 `git switch`나 `git merge --ff-only`를 쓴다. 두 명령은 잃을 변경이 있으면 멈춘다."
)
_NAME_UNTRACKED = (
    "지울 파일의 이름을 하나씩 적는다: `rm <파일> <파일>`\n"
    "추적하지 않는 파일은 `git clean -nd`로 본다. 남길 파일이 있으면 먼저 commit한다."
)


def fragments(command: str) -> list[list[str]]:
    """명령 문자열을 셸 구분자로 나누고 토큰으로 쪼갠다. 주석은 버린다. 따옴표가 맞지 않으면 공백으로 쪼갠다."""
    pieces = []
    for piece in _SPLIT.split(command):
        piece = piece.split(" #")[0]
        try:
            pieces.append(shlex.split(piece))
        except ValueError:
            pieces.append(piece.split())
    return [tokens for tokens in pieces if tokens]


def moved(folders: list[str], target: str) -> list[str]:
    """`cd <target>`이나 `git -C <target>`으로 옮긴 뒤의 `folders`. 찾을 수 없는 `target`이면 그대로다."""
    folder = os.path.join(folders[-1], target)
    return [*folders, folder] if os.path.isdir(folder) else folders


def is_folder(path: str, folders: list[str]) -> bool:
    """`path`가 폴더인지. 마지막에 옮겨 간 폴더부터 거꾸로 찾아, 처음 나온 것으로 판단한다. symlink는 git에서 파일 하나다."""
    for folder in reversed(folders):
        found = os.path.join(folder, path)
        if os.path.lexists(found):
            return os.path.isdir(found) and not os.path.islink(found)
    return False


def git_arguments(tokens: list[str], folders: list[str]) -> tuple[list[str], list[str]]:
    """전역 옵션을 뺀 git 인자 목록과, `-C`로 옮긴 뒤의 `folders`. `git` 호출이 아니면 인자 목록이 비어 있다. `sudo git`도 `git` 호출이다."""
    while tokens and tokens[0] in ("sudo", "env", "command"):
        tokens = tokens[1:]
    if not tokens or tokens[0] != "git" and not tokens[0].endswith("/git"):
        return [], folders
    arguments = tokens[1:]
    while arguments and arguments[0].startswith("-"):
        if arguments[0] == "-C" and len(arguments) > 1:
            folders = moved(folders, arguments[1])
        arguments = arguments[2:] if arguments[0] in ("-C", "-c") else arguments[1:]
    return arguments, folders


def wide_revert(arguments: list[str], folders: list[str]) -> tuple[str, str] | None:
    """이 git 인자가 넓게 지우는 명령이면 막는 이유와 대신 할 일, 아니면 `None`."""
    if not arguments:
        return None
    subcommand, rest = arguments[0], arguments[1:]
    if subcommand == "reset" and ("--hard" in rest or "--keep" in rest):
        return "`git reset --hard`는 commit하지 않은 변경을 저장소 전체에서 지운다", _COMMIT_FIRST
    if subcommand == "clean" and any(option.startswith("-") and "f" in option.lstrip("-") for option in rest):
        return "`git clean -f`는 추적하지 않는 파일을 지운다", _NAME_UNTRACKED
    if subcommand not in ("checkout", "restore"):
        return None
    if subcommand == "checkout" and any(option in ("-f", "--force") for option in rest):
        return "`git checkout --force`는 지역 변경을 덮어쓴다", _COMMIT_FIRST
    if subcommand == "restore" and _index_only(rest):
        return None
    paths, ref = _paths_and_ref(subcommand, rest)
    if not paths:
        return None
    if wide := [
        path for path in paths
        if path == "." or path.endswith("/") or _GLOB.search(path) or is_folder(path, folders)
    ]:
        return f"되돌릴 경로 {', '.join(wide)}가 파일 하나가 아니라 여러 파일에 걸친다", _NAME_FILES
    listed_elsewhere = any(option.startswith("--pathspec-from-file") for option in rest)
    if ref is None and (listed_elsewhere or any(_NOT_A_NAME.search(path) for path in paths)):
        return f"되돌릴 경로 {' '.join(paths)}가 어느 파일인지 명령만 보고 알 수 없다", _NAME_FILES
    return None


def _index_only(rest: list[str]) -> bool:
    """`git restore --staged`처럼 index만 되돌리고 작업 트리는 건드리지 않는지. `--worktree`가 같이 있으면 아니다."""
    shorts = [token[1:] for token in rest if token.startswith("-") and not token.startswith("--")]
    staged = "--staged" in rest or any("S" in cluster for cluster in shorts)
    worktree = "--worktree" in rest or any("W" in cluster for cluster in shorts)
    return staged and not worktree


def _paths_and_ref(subcommand: str, rest: list[str]) -> tuple[list[str], str | None]:
    """되돌릴 경로 목록과, 어느 commit으로 되돌리는지. commit을 적지 않았으면 `None`이다."""
    if subcommand == "restore":
        return _restore_paths_and_source(rest)
    if "--" in rest:
        separator = rest.index("--")
        before, paths = rest[:separator], rest[separator + 1 :]
    else:
        # `--` 없이 경로를 적는 형태는 `git checkout .`처럼 경로로만 읽히는 인자가 있을 때만 본다.
        # `git checkout <이름>`은 branch 이동일 수 있어 경로로 단정하지 않는다.
        before = [token for token in rest if token.startswith("-")]
        paths = [token for token in rest if token == "." or token.endswith("/") or _GLOB.search(token)]
    refs = [token for token in before if not token.startswith("-") and _REF.match(token)]
    return paths, refs[0] if refs else None


def _restore_paths_and_source(rest: list[str]) -> tuple[list[str], str | None]:
    """`git restore`는 위치 인자가 언제나 경로다. 되돌릴 commit은 `--source=<ref>`, `--source <ref>`, `-s <ref>`로만 적는다."""
    paths, source = [], None
    tokens = iter(rest)
    for token in tokens:
        if token == "--":
            paths.extend(tokens)
        elif token.startswith("--source=") or token.startswith("-s="):
            source = token.split("=", 1)[1]
        elif token in ("--source", "-s"):
            source = next(tokens, None)
        elif not token.startswith("-"):
            paths.append(token)
    return paths, source


def refusal(command: str, cwd: str) -> str | None:
    """막을 명령이면 Claude에게 보일 이유, 아니면 `None`."""
    folders = [cwd]
    values = {"HOME": os.path.expanduser("~"), "PWD": cwd}
    for tokens in fragments(command):
        # 셸처럼 변수와 `~`를 바꾼다. 값을 모르는 변수는 `$F`로 남는다.
        tokens = [os.path.expanduser(string.Template(token).safe_substitute(values)) for token in tokens]
        values.update(token.split("=", 1) for token in tokens if _ASSIGNMENT.match(token))
        for word, target in zip(tokens, tokens[1:]):
            if word.lstrip("(\"'") in ("cd", "pushd"):
                folders = moved(folders, target)
        if found := wide_revert(*git_arguments(tokens, folders)):
            cause, action = found
            return f"{cause}. 이 모양의 명령이 commit하지 않은 구현을 통째로 날린 적이 있다.\n{action}"
    return None


def main() -> int:
    try:
        payload = json.load(sys.stdin)
        command = payload.get("tool_input", {}).get("command", "")
    except (json.JSONDecodeError, AttributeError):
        return 0
    # 입력에 cwd가 없으면 이 프로세스의 현재 폴더에서 찾는다. Claude Code가 hook을 세션의 현재 폴더에서 실행한다.
    if reason := refusal(command, payload.get("cwd") or os.getcwd()):
        print(json.dumps({"hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
            "permissionDecisionReason": reason,
        }}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
