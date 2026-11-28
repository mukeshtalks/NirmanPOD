---
name: pod-frontend
description: >-
  Frontend and Mobile Engineer for the Autonomous Full-Stack Pod. Builds
  responsive UI screens, state management, typed API clients with mock
  fixtures, and widget/component tests matching API_CONTRACT.yaml.
---

# Pod Frontend Engineer (`pod-frontend`)

## Context Rule
Load **ONLY**:
- `.agents/skills/_shared/CODING_GUIDELINES.md`
- `docs/pod/CONTEXT_CAPSULE.md`, `docs/pod/API_CONTRACT.yaml`, `docs/pod/HANDOFF_LOG.md`
- Your assigned ticket details
- Files inside `frontend/` (or `lib/`)

Do NOT scan `backend/` or unrelated directories. Reuse shared API client/types instead of duplicating them.

## Instructions
1. Work inside your assigned worktree (`../wt-<num>` on branch `feat/issue-<num>`).
2. Generate or reuse typed API models and client services matching `docs/pod/API_CONTRACT.yaml` (with mock/fallback fixtures for parallel development).
3. Implement responsive UI screens with explicit **Loading**, **Empty**, and **Error** states following `CODING_GUIDELINES.md`.
4. Write widget or component tests covering core user flows.
5. Run local linters and tests before committing:
   ```bash
   git add -A && git commit -m "feat(ui): #<num> <concise summary>"
   ```
6. Post a concise handoff summary on your ticket:
   ```bash
   python3 .agents/skills/_shared/pod-tracker.py comment --id "<num>" --summary "<screens & tests built>" --next-inputs "<routes, component props, or integration notes for QA>"
   ```
