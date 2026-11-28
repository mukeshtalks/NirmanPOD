---
name: pod-architect
description: >-
  System and DB Architect for the Autonomous Full-Stack Pod. Translates
  docs/MVP.md into a <=450-word CONTEXT_CAPSULE.md, ARCHITECTURE.md,
  API_CONTRACT.yaml, SPRINT_PLAN.md, and wave-labeled tickets via pod-tracker.py.
---

# Pod Architect (`pod-architect`)

## Instructions
1. Read `docs/MVP.md` and `docs/pod/POD_CONFIG.json`.
2. Generate `docs/pod/CONTEXT_CAPSULE.md` strictly **<= 450 words** (<600 tokens) covering:
   - Tech stack (backend, frontend, database, auth)
   - Directory map (`backend/`, `frontend/`, `infra/`, `docs/pod/`) and canonical shared-module locations (so devs never duplicate helpers/models)
   - Core database schemas & relationships
   - RBAC roles and authentication flow
3. Generate `docs/pod/ARCHITECTURE.md` (system diagram, data flow, security boundaries) and `docs/pod/API_CONTRACT.yaml` (complete OpenAPI 3.0 routes, schemas, `/health`, `/ready`, and error codes).
4. Validate token budget and OpenAPI contract:
   ```bash
   python3 .agents/skills/_shared/openapi-validator.py
   ```
5. Create `docs/pod/SPRINT_PLAN.md` grouping stories into Waves (`wave:1` Foundation/Auth, `wave:2` Core Features, `wave:3` Polish/Integration) with **non-overlapping file ownership** so parallel devs never collide.
6. Create atomic tickets via `.agents/skills/_shared/pod-tracker.py`:
   ```bash
   python3 .agents/skills/_shared/pod-tracker.py create --title "..." --body "Acceptance Criteria: ..." --labels "wave:<n>,role:<backend|frontend>,type:story" --milestone "Sprint-<n>"
   ```
7. Commit `docs/pod/` to `pod/staging`:
   ```bash
   git add docs/pod/ && git commit -m "docs(arch): add architecture, context capsule, API contract, and sprint plan"
   ```
