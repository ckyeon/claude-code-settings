"""Tests for user/shared/hooks/status-file-stop.py: STATUS.md shape and the once-per-HEAD update question."""
import importlib.util
import os
import subprocess
import tempfile
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
HOOK = os.path.join(HERE, "..", "user", "shared", "hooks", "status-file-stop.py")
spec = importlib.util.spec_from_file_location("status_file_stop", HOOK)
hook = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hook)

GIT_ENV = dict(os.environ, GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")

GOOD = """# 상태

갱신: 2026-12-17

## 목표

- 목표 한 줄.

## 지금 상태

- 되는 것.

## 다음 할 일

- 조건이면: 할 일.

## 정한 것

- 결정. 이유. `docs/decisions.md` "절"

## 최근 끝낸 일

- 2026-12-16 한 일

## 자세한 문서

- `docs/a.md`: 설명.
"""


class Shape(unittest.TestCase):
    def test_the_skeleton_passes(self):
        self.assertEqual(hook.problems(GOOD), [])

    def test_the_title_and_date_line_are_fixed(self):
        self.assertTrue(hook.problems(GOOD.replace("# 상태", "# Status")))
        self.assertTrue(hook.problems(GOOD.replace("갱신: 2026-12-17", "갱신: 2026-13-40")))

    def test_a_bad_date_line_is_reported_once(self):
        self.assertEqual(len(hook.problems(GOOD.replace("갱신: 2026-12-17", "갱신 2026-12-17"))), 1)

    def test_a_missing_title_is_reported_once(self):
        self.assertEqual(len(hook.problems(GOOD.replace("# 상태\n\n", ""))), 1)

    def test_sections_keep_their_names_and_order(self):
        swapped = GOOD.replace("## 목표", "## TMP").replace("## 지금 상태", "## 목표").replace("## TMP", "## 지금 상태")
        self.assertTrue(hook.problems(swapped))
        self.assertTrue(hook.problems(GOOD.replace("## 정한 것", "## 걸린 결정")))

    def test_subsections_and_nested_lists_are_flagged(self):
        self.assertTrue(hook.problems(GOOD.replace("- 되는 것.", "### 세부\n\n- 되는 것.")))
        self.assertTrue(hook.problems(GOOD.replace("- 되는 것.", "- 되는 것.\n  - 하위 목록")))
        self.assertTrue(hook.problems(GOOD.replace("- 되는 것.", "문단으로 쓴 줄.")))

    def test_recent_lines_need_a_date_and_a_summary(self):
        self.assertTrue(hook.problems(GOOD.replace("2026-12-16 한 일", "한 일")))
        self.assertTrue(hook.problems(GOOD.replace("2026-12-16 한 일", "2026-12-16")))

    def test_a_recent_line_that_still_has_its_hash_passes(self):
        self.assertEqual(hook.problems(GOOD.replace("2026-12-16 한 일", "2026-12-16 한 일 `abc1234`")), [])

    def test_recent_lines_stop_at_ten(self):
        ten = "\n".join(f"- 2026-12-{d:02d} 한 일" for d in range(1, 11))
        self.assertEqual(hook.problems(GOOD.replace("- 2026-12-16 한 일", ten)), [])
        self.assertTrue(hook.problems(GOOD.replace("- 2026-12-16 한 일", ten + "\n- 2026-12-11 한 일")))

    def test_the_file_stops_at_the_cap(self):
        def sized(n):
            text = GOOD.replace("- 되는 것.", "- " + "가" * (n - len(GOOD) + len("- 되는 것.") - 2))
            self.assertEqual(len(text), n)
            return text
        self.assertEqual(hook.problems(sized(hook.MAX_CHARS)), [])
        over = hook.problems(sized(hook.MAX_CHARS + 1))
        self.assertTrue(any("suggest-setting" in p for p in over))


class Decision(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.dir = self._tmp.name
        self.git("init", "-q", "-b", "main")

    def tearDown(self):
        self._tmp.cleanup()

    def git(self, *args):
        cmd = ["git", "-C", self.dir, "-c", "user.name=t", "-c", "user.email=t@example.invalid", *args]
        subprocess.run(cmd, check=True, env=GIT_ENV, capture_output=True)

    def write(self, text=GOOD):
        with open(os.path.join(self.dir, "STATUS.md"), "w", encoding="utf-8") as f:
            f.write(text)

    def commit(self, message, *paths):
        if paths:
            self.git("add", *paths)
        self.git("commit", "-q", "--allow-empty", "-m", message)

    def decide(self, active=False):
        return hook.decide({"cwd": self.dir, "stop_hook_active": active})

    def test_silent_without_a_status_file(self):
        self.commit("work")
        self.assertIsNone(self.decide())

    def test_silent_when_the_status_file_is_the_latest_change(self):
        self.write()
        self.commit("status", "STATUS.md")
        self.assertIsNone(self.decide())

    def test_asks_once_per_head_after_a_newer_commit(self):
        self.write()
        self.commit("status", "STATUS.md")
        self.commit("fix a typo")
        asked = self.decide()
        self.assertIn("fix a typo", asked["hookSpecificOutput"]["additionalContext"])
        self.assertNotIn("decision", asked)
        self.assertIsNone(self.decide())
        self.commit("another change")
        self.assertIsNotNone(self.decide())

    def test_an_edited_status_file_is_not_asked_about(self):
        self.write()
        self.commit("status", "STATUS.md")
        self.commit("work")
        self.write(GOOD.replace("- 되는 것.", "- 바뀐 것."))
        self.assertIsNone(self.decide())

    def test_a_status_file_in_another_format_is_left_alone(self):
        self.write("# Status\n\nnot ours\n")
        self.commit("status", "STATUS.md")
        self.commit("work")
        self.assertIsNone(self.decide())

    def test_an_uncommitted_status_file_is_not_asked_about(self):
        self.commit("work")
        self.write()
        self.commit("more work")
        self.assertIsNone(self.decide())

    def test_an_edit_older_than_head_is_asked_about(self):
        self.write()
        self.commit("status", "STATUS.md")
        self.write(GOOD.replace("- 되는 것.", "- 바뀐 것."))
        os.utime(os.path.join(self.dir, "STATUS.md"), (1, 1))
        self.commit("work after the edit")
        self.assertIn("work after the edit", self.decide()["hookSpecificOutput"]["additionalContext"])

    def test_master_counts_as_main(self):
        self.write()
        self.commit("status", "STATUS.md")
        self.commit("work")
        self.git("branch", "-m", "master")
        self.assertIsNotNone(self.decide())

    def test_without_a_place_to_remember_it_does_not_ask(self):
        self.write()
        self.commit("status", "STATUS.md")
        self.commit("work")
        real = hook.git
        no_git_dir = lambda root, *args: None if "--absolute-git-dir" in args else real(root, *args)
        with mock.patch.object(hook, "git", side_effect=no_git_dir):
            self.assertIsNone(self.decide())

    def test_other_branches_are_left_alone(self):
        self.write("broken")
        self.commit("status", "STATUS.md")
        self.git("checkout", "-q", "-b", "feature")
        self.assertIsNone(self.decide())

    def test_a_wrong_shape_blocks_until_it_is_fixed(self):
        self.write(GOOD.replace("## 정한 것", "## 걸린 결정"))
        self.commit("status", "STATUS.md")
        self.assertEqual(self.decide()["decision"], "block")
        self.assertEqual(self.decide()["decision"], "block")

    def test_a_second_block_in_one_turn_only_tells_the_user(self):
        self.write(GOOD.replace("## 정한 것", "## 걸린 결정"))
        self.commit("status", "STATUS.md")
        self.commit("work")
        out = self.decide(active=True)
        self.assertNotIn("decision", out)
        self.assertIn("systemMessage", out)
        self.assertIsNotNone(self.decide())


if __name__ == "__main__":
    unittest.main()
