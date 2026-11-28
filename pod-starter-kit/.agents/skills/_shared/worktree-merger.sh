#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Usage: $0 <branch-name> <worktree-dir>" >&2
  exit 1
fi

BRANCH="$1"
WORKTREE_DIR="$2"

git checkout pod/staging
if git merge --no-ff "$BRANCH" -m "merge: integrate verified $BRANCH into pod/staging"; then
  if [ -d "$WORKTREE_DIR" ]; then
    git worktree remove "$WORKTREE_DIR" --force || true
  fi
  git branch -d "$BRANCH" || true
  echo "MERGED: $BRANCH"
else
  git merge --abort || true
  echo "CONFLICT: $BRANCH" >&2
  exit 1
fi
