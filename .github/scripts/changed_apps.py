#!/usr/bin/env python3
"""Select affected app directories using NUL-delimited Git paths."""

import json
import os
import subprocess

APPS = (
    "stamp_rally_v2_company",
    "stamp_rally_v2_jinguu",
    "stamp_rally_v2_fvm",
    "stamp_rally_v2_member",
    "stamp_rally_v2_new",
)


def changed_apps(paths):
    paths = list(paths)
    if any(path.startswith((".github/workflows/", ".github/scripts/")) for path in paths):
        return list(APPS)
    return [app for app in APPS if any(path.startswith(app + "/") or path == app for path in paths)]


def main():
    event = os.environ["GITHUB_EVENT_NAME"]
    base = os.environ.get("BASE_SHA", "")
    head = os.environ["HEAD_SHA"]
    if event == "workflow_dispatch" or not base or set(base) == {"0"}:
        apps = list(APPS)
    else:
        # PR head and base can diverge, so compare the merge base to the head.
        revisions = f"{base}...{head}" if event == "pull_request" else f"{base}..{head}"
        result = subprocess.check_output(["git", "diff", "--name-only", "-z", revisions])
        apps = changed_apps(os.fsdecode(path) for path in result.split(b"\0") if path)
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
        output.write("apps=" + json.dumps(apps, separators=(",", ":")) + "\n")
    print("Selected apps:", ", ".join(apps) if apps else "none")


if __name__ == "__main__":
    main()
