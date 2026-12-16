#!/usr/bin/env python3
"""main branch의 STATUS.md가 낡았거나 모양이 틀리면 Claude에게 알린다 (ADR 0178).

Stop hook이다. 규칙은 `user/shared/rules/status-file.md`에 있고, 이 hook은 그 가운데 기계로 잴 수 있는 것만 본다.
cwd가 git repo 안이고, repo root에 `STATUS.md`가 있고, 현재 branch가 main이나 master일 때만 동작한다.

- 모양: 제목, "갱신" 줄, 여섯 절과 그 순서, 한 단계 목록, "최근 끝낸 일" 줄의 형식과 개수, 크기 상한을 본다.
  틀리면 고칠 때까지 막는다. 같은 응답 안에서 이미 한 번 막았으면(`stop_hook_active`) 사용자에게 알리기만 한다.
- 갱신: `STATUS.md`를 마지막으로 바꾼 commit 뒤에 commit이 있으면 반영할 것이 있는지 묻는다.
  같은 HEAD에서는 한 번만 묻고, 물어본 HEAD는 git 디렉터리의 `status-file-asked`에 적는다.
  `STATUS.md`가 아직 commit되지 않았거나 working tree에서 고쳐져 있으면 묻지 않는다.
"""

from __future__ import annotations

import datetime
import json
import os
import re
import subprocess
import sys

FILE = "STATUS.md"
BRANCHES = ("main", "master")
TITLE = "# 상태"
SECTIONS = ("목표", "지금 상태", "다음 할 일", "정한 것", "최근 끝낸 일", "자세한 문서")
RECENT = "최근 끝낸 일"
MAX_CHARS = 4000
MAX_RECENT = 10
MAX_LISTED = 10
MARKER = "status-file-asked"
UPDATED = re.compile(r"^갱신: (\d{4}-\d{2}-\d{2})$")
RECENT_LINE = re.compile(r"^- (\d{4}-\d{2}-\d{2}) \S.* `[0-9a-f]{7,40}`$")
RULE = "~/.claude/rules/status-file.md"


def valid_date(text: str) -> bool:
    try:
        datetime.date.fromisoformat(text)
    except ValueError:
        return False
    return True


def problems(text: str) -> list[str]:
    """`STATUS.md` 내용이 규칙의 모양과 어긋나는 곳. 맞으면 빈 list."""
    found: list[str] = []
    lines = text.splitlines()
    if not lines or lines[0] != TITLE:
        found.append(f"첫 줄이 `{TITLE}`가 아니다.")
    rest = [(n, line) for n, line in enumerate(lines[1:], start=2)]
    body = [(n, line) for n, line in rest if line.strip()]
    first = body[0] if body else None
    match = UPDATED.match(first[1]) if first else None
    if not match or not valid_date(match.group(1)):
        found.append("제목 다음 줄이 `갱신: YYYY-MM-DD`가 아니다.")

    headings: list[str] = []
    current: str | None = None
    recent: list[tuple[int, str]] = []
    for n, line in body[1:] if match else body:
        if line.startswith("#"):
            if line.startswith("## ") and not line.startswith("###"):
                current = line[3:].strip()
                headings.append(current)
            else:
                found.append(f"{n}행: 절 제목은 `## `만 쓴다. `{line}`")
            continue
        if current is None:
            found.append(f"{n}행: \"갱신\" 줄과 첫 절 사이에 내용이 있다. `{line}`")
        elif not line.startswith("- "):
            found.append(f"{n}행: \"{current}\" 절에 한 단계 목록이 아닌 줄이 있다. `{line}`")
        elif current == RECENT:
            recent.append((n, line))
    if tuple(headings) != SECTIONS:
        found.append("절은 이 순서로 하나씩 둔다: " + ", ".join(SECTIONS) + ". 지금은: " + (", ".join(headings) or "없음"))

    for n, line in recent:
        date = RECENT_LINE.match(line)
        if not date or not valid_date(date.group(1)):
            found.append(f"{n}행: \"{RECENT}\" 줄은 ``- YYYY-MM-DD 한 줄 요약 `hash` `` 형식으로 쓴다. `{line}`")
    if len(recent) > MAX_RECENT:
        found.append(f"\"{RECENT}\"이 {len(recent)}줄이다. 많아도 {MAX_RECENT}줄까지 적는다.")
    if len(text) > MAX_CHARS:
        found.append(f"파일이 {len(text):,}자로 상한 {MAX_CHARS:,}자를 넘는다. 자세한 내용을 문서로 옮겨 줄이고, "
                     "suggest-setting skill로 규칙에 건의를 남긴다. 건의에는 넘친 크기와 줄이기 어려웠던 내용을 적는다.")
    return found


def git(root: str, *args: str) -> str | None:
    try:
        done = subprocess.run(["git", "-C", root, *args], capture_output=True, text=True, timeout=5)
    except (OSError, subprocess.TimeoutExpired):
        return None
    return done.stdout.strip() if done.returncode == 0 else None


def unreflected(root: str) -> list[str]:
    """`STATUS.md`를 마지막으로 바꾼 commit 뒤의 commit들. 물을 것이 없으면 빈 list."""
    last = git(root, "log", "-1", "--format=%H", "--", FILE)
    if not last or git(root, "status", "--porcelain", "--", FILE) != "":
        return []
    log = git(root, "log", "--format=%h %s", f"{last}..HEAD")
    return log.splitlines() if log else []


def decide(payload: dict) -> dict | None:
    """hook이 stdout에 낼 JSON. 할 말이 없으면 `None`."""
    cwd = payload.get("cwd")
    if not isinstance(cwd, str) or not os.path.isdir(cwd):
        return None
    root = git(cwd, "rev-parse", "--show-toplevel")
    if not root or not os.path.isfile(os.path.join(root, FILE)):
        return None
    if git(root, "symbolic-ref", "--quiet", "--short", "HEAD") not in BRANCHES:
        return None
    try:
        with open(os.path.join(root, FILE), encoding="utf-8") as f:
            found = problems(f.read())
    except (OSError, UnicodeDecodeError) as e:
        found = [f"파일을 UTF-8로 읽지 못했다: {e}"]
    active = bool(payload.get("stop_hook_active"))

    question = None
    if not active:
        commits = unreflected(root)
        head = git(root, "rev-parse", "HEAD")
        marker = git(root, "rev-parse", "--absolute-git-dir")
        marker = os.path.join(marker, MARKER) if marker else None
        try:
            asked = open(marker).read().strip() if marker and os.path.exists(marker) else None
        except OSError:
            asked = None
        if commits and head and asked != head:
            shown = commits[:MAX_LISTED] + ([f"… 외 {len(commits) - MAX_LISTED}개"] if len(commits) > MAX_LISTED else [])
            question = (f"`{FILE}`를 마지막으로 바꾼 commit 뒤에 main에 commit이 {len(commits)}개 있다.\n"
                        + "\n".join(f"- {c}" for c in shown)
                        + f"\n{RULE}의 \"고치는 때\"에 따라, 끝낸 일이나 새 할 일이 있으면 `{FILE}`를 고친다. "
                          "반영할 것이 없으면 그렇다고 한 줄로 말하고 끝낸다. 같은 HEAD에서는 다시 묻지 않는다.")
            try:
                with open(marker, "w") as f:
                    f.write(head + "\n")
            except (OSError, TypeError):
                pass

    if found:
        listed = "\n".join(f"- {p}" for p in found)
        if active:
            return {"systemMessage": f"{FILE}의 모양이 아직 규칙과 다르다.\n{listed}"}
        reason = f"`{FILE}`의 모양이 {RULE}의 \"쓰는 법\"과 다르다. 고친 뒤 끝낸다.\n{listed}"
        return {"decision": "block", "reason": reason + ("\n\n" + question if question else "")}
    if question:
        return {"hookSpecificOutput": {"hookEventName": "Stop", "additionalContext": question}}
    return None


def main() -> None:
    try:
        payload = json.load(sys.stdin)
        out = decide(payload if isinstance(payload, dict) else {})
    except Exception:
        return
    if out:
        json.dump(out, sys.stdout, ensure_ascii=False)


if __name__ == "__main__":
    main()
