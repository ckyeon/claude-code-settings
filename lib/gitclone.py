"""git clone that tries again after a failure.

A clone from GitHub sometimes fails for a moment (`fatal: expected 'packfile'`)
and works when run again. Every tool that clones an upstream goes through
clone() so one such failure does not end the run (ADR 0168).
"""
import shutil
import subprocess
import time

# Seconds to wait before the second and the third attempt.
PAUSES = (2, 5)


def clone(url, dest, *flags, timeout=None):
    """Clone url into dest with the given git clone flags.

    Returns None on success, or the last line of git's error output after the
    last attempt failed. A failed attempt's partial dest is removed before the
    next one. A timeout is not tried again: the caller's timeout already says
    how long it is willing to wait.
    """
    error = "clone failed"
    for attempt in range(len(PAUSES) + 1):
        if attempt:
            shutil.rmtree(dest, ignore_errors=True)
            time.sleep(PAUSES[attempt - 1])
        try:
            subprocess.run(["git", "clone", "--quiet", *flags, url, dest],
                           check=True, capture_output=True, text=True, timeout=timeout)
            return None
        except subprocess.TimeoutExpired:
            return "clone timed out"
        except subprocess.CalledProcessError as e:
            lines = (e.stderr or "").strip().splitlines()
            error = lines[-1] if lines else "clone failed"
    return error
