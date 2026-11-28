#!/usr/bin/env bash
set -euo pipefail

# Synchronizes Pod labels, Sprint milestones, and optional GitHub Project board.
if ! command -v gh >/dev/null 2>&1; then
  echo "ERROR: GitHub CLI (gh) is not installed." >&2
  exit 1
fi

if ! gh repo view >/dev/null 2>&1; then
  echo "WARNING: No GitHub remote repository detected; skipping remote sync."
  exit 0
fi

LABELS=(
  "wave:1:#0E8A16"
  "wave:2:#1D76DB"
  "wave:3:#5319E7"
  "role:backend:#D93F0B"
  "role:frontend:#FBCA04"
  "role:devops:#006B75"
  "type:epic:#3E4B9E"
  "type:story:#0075CA"
  "type:bug:#EE0701"
  "qa:passed:#2EA44F"
  "qa:in-review:#FBCA04"
  "blocked:#B60205"
)

for lbl in "${LABELS[@]}"; do
  color="${lbl##*:}"
  name="${lbl%:*}"
  gh label create "$name" --color "$color" --force >/dev/null 2>&1 || true
done

# Create Sprint / Wave milestones
for sprint in "Sprint-1-Foundation" "Sprint-2-Core" "Sprint-3-Polish"; do
  gh api repos/:owner/:repo/milestones -f title="$sprint" >/dev/null 2>&1 || true
done

# Best-effort GitHub Project creation (requires 'project' token scope)
REPO_NAME="$(basename "$PWD")"
if gh project list --owner "@me" >/dev/null 2>&1; then
  gh project create --owner "@me" --title "${REPO_NAME} NirmanPod" >/dev/null 2>&1 || true
  echo "GitHub Project synced (or already exists)."
else
  echo "Note: 'gh project' scope not enabled; using GitHub Milestones + Wave labels for Sprint tracking."
fi

echo "GitHub Pod labels and Sprint milestones synchronized."
