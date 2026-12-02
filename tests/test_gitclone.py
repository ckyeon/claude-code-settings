"""Tests for lib/gitclone.py: a clone that fails for a moment is tried again."""
import os
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "lib"))
import gitclone


def failure(stderr):
    return subprocess.CalledProcessError(128, ["git", "clone"], stderr=stderr)


class Clone(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.dest = os.path.join(self._tmp.name, "clone")
        patcher = mock.patch.object(gitclone, "PAUSES", (0, 0))
        patcher.start()
        self.addCleanup(patcher.stop)

    def test_a_failure_then_a_success_returns_none_and_starts_from_an_empty_dest(self):
        seen = []

        def run(args, **_kwargs):
            seen.append(os.path.exists(self.dest))
            if len(seen) == 1:
                os.makedirs(os.path.join(self.dest, ".git"))  # what a failed clone leaves
                raise failure("fatal: expected 'packfile'\n")
            return subprocess.CompletedProcess(args, 0)

        with mock.patch.object(gitclone.subprocess, "run", side_effect=run):
            self.assertIsNone(gitclone.clone("https://example.invalid/r", self.dest, "--no-checkout"))
        self.assertEqual(seen, [False, False])

    def test_three_failures_return_the_last_error_line(self):
        errors = [failure("fatal: one\n"), failure("fatal: two\n"), failure("warning: x\nfatal: three\n")]
        with mock.patch.object(gitclone.subprocess, "run", side_effect=errors) as run:
            self.assertEqual(gitclone.clone("https://example.invalid/r", self.dest), "fatal: three")
        self.assertEqual(run.call_count, 3)

    def test_a_timeout_is_not_tried_again(self):
        timeout = subprocess.TimeoutExpired(["git", "clone"], 1)
        with mock.patch.object(gitclone.subprocess, "run", side_effect=timeout) as run:
            self.assertEqual(gitclone.clone("https://example.invalid/r", self.dest, timeout=1),
                             "clone timed out")
        self.assertEqual(run.call_count, 1)


if __name__ == "__main__":
    unittest.main()
