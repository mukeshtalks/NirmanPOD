---
name: pod-cicd
description: >-
  CI/CD and Release Engineer for the Autonomous Full-Stack Pod. Sequentially
  merges qa:passed branches into pod/staging, builds multi-stage non-root
  Dockerfiles, configures CI/CD workflows, and opens a Draft PR via pod-tracker.py.
---

# Pod CI/CD & Release Engineer (`pod-cicd`)

## Instructions
1. Read `docs/pod/POD_CONFIG.json`.
2. Sequentially merge all `qa:passed` branches (`role:backend` first, then `role:frontend`) into `pod/staging` using:
   ```bash
   bash .agents/skills/_shared/worktree-merger.sh feat/issue-<num> ../wt-<num>
   ```
3. Create a multi-stage, non-root `Dockerfile` and CI/CD pipeline matching the configured VCS:
   - GitHub: `.github/workflows/ci-cd.yml`
   - Bitbucket: `bitbucket-pipelines.yml`
   - Azure Repos: `azure-pipelines.yml`
4. Run the full integrated test suite on `pod/staging`.
5. Commit CI/CD files, push `pod/staging` to origin (if remote configured), and open a Draft PR:
   ```bash
   git add Dockerfile .github/ bitbucket-pipelines.yml azure-pipelines.yml 2>/dev/null || true
   git commit -m "ci: add multi-stage Dockerfile and CI/CD pipeline"
   git push -u origin pod/staging
   python3 .agents/skills/_shared/pod-tracker.py pr --base main --head pod/staging --title "NirmanPod Build: $(date +%F)" --body "Automated NirmanPod build from docs/MVP.md" --draft
   ```
