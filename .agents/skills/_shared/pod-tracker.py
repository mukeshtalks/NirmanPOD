#!/usr/bin/env python3
"""Unified VCS & Issue Tracker adapter for the Autonomous Full-Stack Pod.

Supports:
  - VCS: github (gh CLI), bitbucket (REST API), azure_repos (az CLI), local
  - Tracker: github (gh CLI), jira (REST API v3), azure_devops (az boards), local (docs/pod/BACKLOG.md)

Reads configuration from docs/pod/POD_CONFIG.json.
"""

import argparse
import base64
import json
import os
import pathlib
import subprocess
import sys
import urllib.error
import urllib.request

CONFIG_PATH = pathlib.Path("docs/pod/POD_CONFIG.json")
BACKLOG_PATH = pathlib.Path("docs/pod/BACKLOG.md")


def load_config() -> dict:
    if not CONFIG_PATH.exists():
        return {"vcs": "github", "tracker": "github"}
    return json.loads(CONFIG_PATH.read_text(encoding="utf-8"))


def run(cmd: list[str], check: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, text=True, capture_output=True, check=check)


def http_json(url: str, method: str = "GET", payload: dict | None = None, headers: dict | None = None) -> dict:
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers=headers or {})
    req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            body = resp.read().decode("utf-8")
            return json.loads(body) if body else {}
    except urllib.error.HTTPError as exc:
        err_body = exc.read().decode("utf-8", errors="replace")
        print(f"HTTP {exc.code} error on {url}: {err_body}", file=sys.stderr)
        sys.exit(1)


def jira_headers() -> tuple[str, dict]:
    base = os.environ["JIRA_BASE_URL"].rstrip("/")
    email = os.environ["JIRA_EMAIL"]
    token = os.environ["JIRA_API_TOKEN"]
    auth = base64.b64encode(f"{email}:{token}".encode()).decode()
    return base, {"Authorization": f"Basic {auth}", "Accept": "application/json"}


def bitbucket_headers() -> dict:
    token = os.environ.get("BITBUCKET_TOKEN", "")
    if token:
        return {"Authorization": f"Bearer {token}"}
    user = os.environ["BITBUCKET_USERNAME"]
    app_pw = os.environ["BITBUCKET_APP_PASSWORD"]
    auth = base64.b64encode(f"{user}:{app_pw}".encode()).decode()
    return {"Authorization": f"Basic {auth}"}


def cmd_create(args: argparse.Namespace) -> None:
    cfg = load_config()
    tracker = cfg.get("tracker", "github")
    labels = [x.strip() for x in args.labels.split(",") if x.strip()]

    if tracker == "github":
        cmd = ["gh", "issue", "create", "--title", args.title, "--body", args.body]
        for lbl in labels:
            cmd.extend(["--label", lbl])
        if args.milestone:
            cmd.extend(["--milestone", args.milestone])
        res = run(cmd)
        print(res.stdout.strip())
    elif tracker == "jira":
        base, hdrs = jira_headers()
        project_key = cfg["jira_project_key"]
        payload = {
            "fields": {
                "project": {"key": project_key},
                "summary": args.title,
                "description": {
                    "type": "doc",
                    "version": 1,
                    "content": [{"type": "paragraph", "content": [{"type": "text", "text": args.body}]}],
                },
                "issuetype": {"name": args.issue_type or "Story"},
                "labels": [l.replace(":", "-") for l in labels],
            }
        }
        out = http_json(f"{base}/rest/api/3/issue", method="POST", payload=payload, headers=hdrs)
        print(out.get("key", ""))
    elif tracker == "azure_devops":
        cmd = [
            "az", "boards", "work-item", "create",
            "--title", args.title,
            "--type", args.issue_type or "User Story",
            "--description", args.body,
            "--output", "json",
        ]
        if cfg.get("azdo_org"):
            cmd.extend(["--org", cfg["azdo_org"]])
        if cfg.get("azdo_project"):
            cmd.extend(["--project", cfg["azdo_project"]])
        res = run(cmd)
        print(json.loads(res.stdout).get("id", ""))
    else:
        BACKLOG_PATH.parent.mkdir(parents=True, exist_ok=True)
        existing = BACKLOG_PATH.read_text(encoding="utf-8") if BACKLOG_PATH.exists() else "# Local Backlog\n\n"
        num = existing.count("\n## [") + 1
        entry = f"## [#{num}] {args.title}\n- Labels: {', '.join(labels)}\n- Status: open\n- Body: {args.body}\n\n"
        BACKLOG_PATH.write_text(existing + entry, encoding="utf-8")
        print(f"#{num}")


def cmd_comment(args: argparse.Namespace) -> None:
    cfg = load_config()
    tracker = cfg.get("tracker", "github")
    text = f"**Summary:** {args.summary}\n\n**Inputs for Next Task:** {args.next_inputs}"

    if tracker == "github":
        run(["gh", "issue", "comment", str(args.id), "--body", text])
    elif tracker == "jira":
        base, hdrs = jira_headers()
        payload = {
            "body": {
                "type": "doc",
                "version": 1,
                "content": [{"type": "paragraph", "content": [{"type": "text", "text": text}]}],
            }
        }
        http_json(f"{base}/rest/api/3/issue/{args.id}/comment", method="POST", payload=payload, headers=hdrs)
    elif tracker == "azure_devops":
        cmd = ["az", "boards", "work-item", "update", "--id", str(args.id), "--discussion", text]
        if cfg.get("azdo_org"):
            cmd.extend(["--org", cfg["azdo_org"]])
        run(cmd)
    else:
        BACKLOG_PATH.parent.mkdir(parents=True, exist_ok=True)
        with BACKLOG_PATH.open("a", encoding="utf-8") as f:
            f.write(f"### Update on #{args.id}\n{text}\n\n")
    print(f"Updated ticket {args.id} ({tracker}).")


def cmd_label(args: argparse.Namespace) -> None:
    cfg = load_config()
    tracker = cfg.get("tracker", "github")
    if tracker == "github":
        run(["gh", "issue", "edit", str(args.id), "--add-label", args.label])
    elif tracker == "jira":
        base, hdrs = jira_headers()
        http_json(
            f"{base}/rest/api/3/issue/{args.id}",
            method="PUT",
            payload={"update": {"labels": [{"add": args.label.replace(":", "-")}]}},
            headers=hdrs,
        )
    elif tracker == "azure_devops":
        cmd = ["az", "boards", "work-item", "update", "--id", str(args.id), "--fields", f"System.Tags={args.label}"]
        if cfg.get("azdo_org"):
            cmd.extend(["--org", cfg["azdo_org"]])
        run(cmd)
    else:
        with BACKLOG_PATH.open("a", encoding="utf-8") as f:
            f.write(f"- Label `{args.label}` added to #{args.id}\n")
    print(f"Labeled {args.id} with {args.label}.")


def cmd_pr(args: argparse.Namespace) -> None:
    cfg = load_config()
    vcs = cfg.get("vcs", "github")
    if vcs == "github":
        cmd = ["gh", "pr", "create", "--base", args.base, "--head", args.head, "--title", args.title, "--body", args.body]
        if args.draft:
            cmd.append("--draft")
        res = run(cmd)
        print(res.stdout.strip())
    elif vcs == "bitbucket":
        ws = cfg["bitbucket_workspace"]
        slug = cfg["bitbucket_repo_slug"]
        payload = {
            "title": args.title,
            "description": args.body,
            "source": {"branch": {"name": args.head}},
            "destination": {"branch": {"name": args.base}},
        }
        out = http_json(
            f"https://api.bitbucket.org/2.0/repositories/{ws}/{slug}/pullrequests",
            method="POST",
            payload=payload,
            headers=bitbucket_headers(),
        )
        print(out.get("links", {}).get("html", {}).get("href", "PR created"))
    elif vcs == "azure_repos":
        cmd = [
            "az", "repos", "pr", "create",
            "--source-branch", args.head,
            "--target-branch", args.base,
            "--title", args.title,
            "--description", args.body,
            "--output", "json",
        ]
        if args.draft:
            cmd.append("--draft")
        res = run(cmd)
        print(json.loads(res.stdout).get("pullRequestId", ""))
    else:
        print(f"Local VCS mode: merge {args.head} -> {args.base} manually for UAT.")


def main() -> None:
    parser = argparse.ArgumentParser(description="Pod Unified VCS & Tracker Adapter")
    sub = parser.add_subparsers(dest="command", required=True)

    p_create = sub.add_parser("create")
    p_create.add_argument("--title", required=True)
    p_create.add_argument("--body", required=True)
    p_create.add_argument("--labels", default="")
    p_create.add_argument("--milestone", default="")
    p_create.add_argument("--issue-type", default="Story")
    p_create.set_defaults(func=cmd_create)

    p_comment = sub.add_parser("comment")
    p_comment.add_argument("--id", required=True)
    p_comment.add_argument("--summary", required=True)
    p_comment.add_argument("--next-inputs", required=True)
    p_comment.set_defaults(func=cmd_comment)

    p_label = sub.add_parser("label")
    p_label.add_argument("--id", required=True)
    p_label.add_argument("--label", required=True)
    p_label.set_defaults(func=cmd_label)

    p_pr = sub.add_parser("pr")
    p_pr.add_argument("--base", default="main")
    p_pr.add_argument("--head", default="pod/staging")
    p_pr.add_argument("--title", required=True)
    p_pr.add_argument("--body", required=True)
    p_pr.add_argument("--draft", action="store_true")
    p_pr.set_defaults(func=cmd_pr)

    args = parser.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
