"""Select Android apps from a pull request, push, or manual run."""

import json
import os
import subprocess


APPS = ("company", "new", "jinguu", "member", "fvm")


def select_apps(event, base, head, requested_app):
    if event == "workflow_dispatch":
        if requested_app not in APPS:
            raise ValueError("Unknown Android app")
        return [requested_app]

    if event == "pull_request":
        revisions = [f"{base}...{head}"]
    elif not base or set(base) == {"0"}:
        revisions = ["--root", "-r", head]
    else:
        revisions = [base, head]

    command = ["git", "diff-tree", "--no-commit-id"] if "--root" in revisions else ["git", "diff"]
    paths = subprocess.check_output(
        [*command, "--no-renames", "--name-only", "-z", *revisions, "--"]
    ).split(b"\0")
    return [
        app for app in APPS
        if any(path.startswith(f"stamp_rally_v2_{app}/".encode()) for path in paths)
    ]


if __name__ == "__main__":
    apps = select_apps(
        os.environ["GITHUB_EVENT_NAME"],
        os.environ.get("BASE_SHA", ""),
        os.environ["HEAD_SHA"],
        os.environ.get("REQUESTED_APP", ""),
    )
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
        output.write(f"apps={json.dumps(apps)}\n")
