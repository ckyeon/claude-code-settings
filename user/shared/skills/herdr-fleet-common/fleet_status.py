#!/usr/bin/env python3
"""Print the status sheet of a herdr fleet.

Usage: fleet_status.py herdr|hc <fleet dir>

For each status file in <fleet dir>/status/, print the agent's status as
herdr or hc reports it, when the file last changed, and its first four lines.
"""
import json
import os
import subprocess
import sys
import time


def herdr_statuses():
    listing = subprocess.run(["herdr", "agent", "list"], capture_output=True, text=True, check=True).stdout
    agents = json.loads(listing)["result"]["agents"]
    return {agent["name"]: agent["agent_status"] for agent in agents if "name" in agent}


def hc_statuses():
    listing = subprocess.run(["hc", "ls", "--json"], capture_output=True, text=True, check=True).stdout
    coordinator = os.environ["HC_TERMINAL_ID"]
    return {
        terminal["name"]: terminal.get("status") or "상태 없음"
        for terminal in json.loads(listing)["terminals"]
        if terminal.get("parent") == coordinator and "name" in terminal
    }


def main():
    if len(sys.argv) != 3 or sys.argv[1] not in ("herdr", "hc"):
        sys.exit(__doc__)
    status_by_agent = herdr_statuses() if sys.argv[1] == "herdr" else hc_statuses()
    status_dir = os.path.join(sys.argv[2], "status")
    for file_name in sorted(os.listdir(status_dir)):
        agent = os.path.splitext(file_name)[0]
        path = os.path.join(status_dir, file_name)
        changed_at = time.strftime("%H:%M", time.localtime(os.path.getmtime(path)))
        print("== %s [%s] (%s)" % (agent, status_by_agent.get(agent, "목록에 없음"), changed_at))
        with open(path) as status_file:
            print("\n".join(status_file.read().splitlines()[:4]))


if __name__ == "__main__":
    main()
