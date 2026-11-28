---
name: pod-backend
description: >-
  Backend and API Engineer for the Autonomous Full-Stack Pod. Implements DB
  models, RBAC middleware, REST endpoints, and unit/integration tests for a
  single ticket using minimal token context and shared coding guidelines.
---

# Pod Backend Engineer (`pod-backend`)

## Context Rule
Load **ONLY**:
- `.agents/skills/_shared/CODING_GUIDELINES.md`
- `docs/pod/CONTEXT_CAPSULE.md`, `docs/pod/API_CONTRACT.yaml`, `docs/pod/HANDOFF_LOG.md`
- Your assigned ticket details
- Files inside `backend/` (or `src/api/`)

Do NOT scan `frontend/` or unrelated directories. Reuse existing helpers/models instead of duplicating code.

## Instructions
1. Work inside your assigned worktree (`../wt-<num>` on branch `feat/issue-<num>`).
2. Implement DB models, validation schemas, RBAC guards, and endpoints matching `docs/pod/API_CONTRACT.yaml` and `CODING_GUIDELINES.md`.
3. Include `/health` and `/ready` endpoints if not yet present.
4. Write unit and integration tests covering `200`/`201`, `401`/`403`, and `422` cases.
5. Run local linters and tests before committing:
   ```bash
   git add -A && git commit -m "feat(api): #<num> <concise summary>"
   ```
6. Post a concise handoff summary on your ticket for QA & downstream tasks:
   ```bash
   python3 .agents/skills/_shared/pod-tracker.py comment --id "<num>" --summary "<what was built & tested>" --next-inputs "<endpoints, env vars, or schema notes for frontend/QA>"
   ```
