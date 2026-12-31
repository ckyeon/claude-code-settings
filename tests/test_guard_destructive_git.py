"""Tests for user/shared/hooks/guard-destructive-git.py: which git commands count as reverting several files."""
import importlib.util
import json
import os
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
HOOK = os.path.join(HERE, "..", "user", "shared", "hooks", "guard-destructive-git.py")
spec = importlib.util.spec_from_file_location("guard_destructive_git", HOOK)
hook = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hook)

# `x` is a folder at the top and a file in `sub`, so a lookup in the wrong folder gives the wrong answer.
FILES = ("a.ts", "app/(group)/a.tsx", "app/[id]/page.tsx", "b.ts", "list.txt", "my dir/a.ts", "src/a.ts", "sub/inner/a.ts", "sub/x",
         "x/a.ts")


class Refusal(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.dir = self._tmp.name
        for rel in FILES:
            path = os.path.join(self.dir, rel)
            os.makedirs(os.path.dirname(path), exist_ok=True)
            open(path, "w").close()

    def tearDown(self):
        self._tmp.cleanup()

    def blocks(self, *commands):
        for command in commands:
            with self.subTest(command):
                self.assertIsNotNone(hook.refusal(command, self.dir))

    def passes(self, *commands):
        for command in commands:
            with self.subTest(command):
                self.assertIsNone(hook.refusal(command, self.dir))

    def test_commands_that_reach_the_whole_tree_are_blocked(self):
        self.blocks("git reset --hard", "git clean -fd", "git checkout --force main", "LANG=C git reset --hard",
                    "git reset \\\n  --hard", "(cd sub && git reset --hard)", "(git reset --hard)")

    def test_a_reset_that_git_itself_stops_before_losing_changes_passes(self):
        self.passes("git reset --keep HEAD~1", "git reset --keep")

    def test_a_dot_a_slash_or_a_glob_is_blocked_with_or_without_a_commit(self):
        self.blocks("git restore .", "git checkout .", "git checkout -- src/", "git checkout HEAD -- src/",
                    "git restore '*.ts'", "git checkout HEAD -- 'src/*.ts'")

    def test_a_folder_written_without_a_slash_is_blocked_with_or_without_a_commit(self):
        self.blocks("git checkout HEAD -- src", "git checkout -- src", "git restore src", "git restore --source=HEAD src",
                    "git checkout HEAD -- a.ts src", 'git checkout HEAD -- "my dir"', "git checkout HEAD -- 'app/(group)'")

    def test_files_named_one_by_one_pass_with_or_without_a_commit(self):
        self.passes("git restore a.ts", "git checkout -- a.ts b.ts", "git checkout HEAD -- a.ts",
                    'git restore "my dir/a.ts"', "git restore a.ts 2>/dev/null", "git checkout HEAD -- a.ts  # not src",
                    "git restore a.ts \\\n  b.ts")

    def test_a_name_with_brackets_is_one_file_unless_it_matches_another(self):
        self.passes("git restore 'app/[id]/page.tsx'")
        self.blocks("git restore 'app/[slug]/page.tsx'", "git restore 'app/[id]'")
        os.mkdir(os.path.join(self.dir, "app/i"))
        open(os.path.join(self.dir, "app/i/page.tsx"), "w").close()
        self.blocks("git restore 'app/[id]/page.tsx'")

    def test_a_path_that_is_gone_from_disk_passes(self):
        self.passes("git restore gone.ts", "git checkout HEAD -- gone")

    def test_a_symlink_to_a_folder_is_one_file(self):
        os.symlink("src", os.path.join(self.dir, "link"))
        self.passes("git checkout HEAD -- link")

    def test_a_path_is_looked_up_in_the_folder_the_command_moves_to(self):
        self.blocks("git -C sub checkout HEAD -- inner", "git -C sub -C inner restore ../inner",
                    "cd sub && git restore inner", f"cd {self.dir}/sub && git restore inner",
                    "(cd sub && git restore inner; ls)", 'bash -c "cd sub && git restore inner; ls"',
                    "pushd sub; git restore inner; popd", 'cd "$PWD/sub" && git restore inner',
                    "(cd sub && git checkout HEAD -- inner) 2>&1")
        self.passes("git -C sub restore x", "cd sub && git restore x", "(cd sub && git restore x)")

    def test_the_home_folder_is_known(self):
        with mock.patch.dict(os.environ, HOME=self.dir):
            self.blocks("cd ~/sub && git restore inner", 'cd "$HOME/sub" && git restore inner')

    def test_a_path_missing_there_is_looked_up_where_the_command_was_before(self):
        self.blocks("(cd sub && ls); git restore src", "cd nowhere; git restore src",
                    "(cd src && ls); cd sub && git restore inner", "(cd src && ls); git -C sub restore inner")

    def test_a_variable_set_in_the_command_is_read_as_its_value(self):
        self.passes("F=a.ts; git checkout -- $F", 'D=sub; cd "$D" && git restore x')
        self.blocks('D=src; git checkout HEAD -- "${D}"')

    def test_a_revert_that_hides_its_file_names_has_to_name_a_commit(self):
        self.blocks("git checkout -- $(git diff --name-only)", "git checkout -- `cat list.txt`", 'git restore "$FILE"',
                    'D="src sub"; git restore $D', "D=(src sub); git restore $D", "git checkout -- {a,b}.ts",
                    "git restore ':!a.ts'", "git restore --pathspec-from-file list.txt",
                    "git restore --pathspec-from-file=list.txt")
        self.passes('git checkout HEAD -- "$FILE"')

    def test_a_name_without_dashes_may_be_a_branch(self):
        self.passes("git checkout src", "git checkout -b topic src")

    def test_the_commit_is_not_read_as_a_path(self):
        self.passes("git checkout src -- a.ts", "git restore --source src a.ts", "git restore -s src a.ts")

    def test_only_unstaging_a_folder_passes(self):
        self.passes("git restore --staged src")
        self.blocks("git restore --staged --worktree src")

    def test_the_refusal_names_the_path_and_says_what_to_do_now(self):
        reason = hook.refusal("git checkout HEAD -- a.ts src", self.dir)
        self.assertIn("되돌릴 경로 src가", reason)
        self.assertIn("`git restore <파일> <파일>`", reason)
        self.assertIn("먼저 commit한다", reason)


class Main(unittest.TestCase):
    def run_hook(self, stdin, cwd=None):
        return subprocess.run([sys.executable, HOOK], input=stdin, capture_output=True, text=True, cwd=cwd)

    def test_unreadable_input_prints_nothing(self):
        proc = self.run_hook("not json")
        self.assertEqual((proc.returncode, proc.stdout), (0, ""))

    def test_a_refusal_denies_the_call_even_when_the_input_has_no_cwd(self):
        with tempfile.TemporaryDirectory() as tmp:
            os.mkdir(os.path.join(tmp, "src"))
            proc = self.run_hook(json.dumps({"tool_input": {"command": "git checkout HEAD -- src"}}), cwd=tmp)
        out = json.loads(proc.stdout)["hookSpecificOutput"]
        self.assertEqual((out["hookEventName"], out["permissionDecision"]), ("PreToolUse", "deny"))
        self.assertIn("src", out["permissionDecisionReason"])


if __name__ == "__main__":
    unittest.main()
