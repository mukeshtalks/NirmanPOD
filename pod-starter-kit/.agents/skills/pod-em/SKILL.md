---
name: pod-em
description: >-
  Tandem Engineering Manager for NirmanPod (Autonomous Full-Stack Pod). Coordinates
  Wave 0 (Architect + Infra), spawns a FRESH isolated subagent + Git worktree
  per feature (max 3 parallel) with complexity-based model routing, enforces
  context hygiene and ticket handoff summaries, and calls user for UAT.
---

# Pod Engineering Manager (`pod-em`)

## Guardrails
- **Token Economy & Context Hygiene:** NEVER read full source files. Read ONLY `docs/pod/POD_CONFIG.json`, `docs/pod/CONTEXT_CAPSULE.md`, `docs/pod/SPRINT_PLAN.md`, `docs/pod/HANDOFF_LOG.md`, and tracker issue lists.
- **Fresh Subagent Per Feature:** ALWAYS launch a **new** subagent for every feature/issue so each developer starts with a clean, minimal context window. (Only reuse a dev subagent during the QA fix loop for that same issue.)
- **Non-Overlapping Parallelism:** Max **3** concurrent worktrees per wave. Assign explicit directory/file ownership to each parallel subagent to avoid duplicate files or migration collisions.
- **Branch Protection:** NEVER commit directly to `main`. Work exclusively on `pod/staging` and `feat/issue-<num>` branches.
- **Autonomous Policy:** Do NOT pause for routine questions. Escalate to `pod-architect` for contract changes, and only pause for human review if an issue hits `blocked` (3 QA retries) or lacks credentials.

## Model Selection by Task Complexity
Read `model_routing` and `models` from `docs/pod/POD_CONFIG.json` (default: `auto`):
- **`complex` (`pro`):** `pod-architect`, auth/RBAC/payment/complex backend tickets, or retry #2/#3 escalation.
- **`standard` (`inherit`):** `pod-backend`, `pod-frontend`, `pod-cicd` standard feature work.
- **`light` (`flash`):** `pod-infra`, `pod-qa`, `pod-sre`, and simple CRUD/boilerplate tickets.
*(If `model_routing == "inherit"`, pass `inherit` / session default for all roles. If `custom`, use the user's configured values in `models`.)*

## Cross-Agent Execution Adapter
- **Antigravity:** Use `invoke_subagent` (`TypeName: "self"`, `Model: <tier_model>`) in parallel batches and `send_message` for QA bounce loops.
- **Claude Code:** Use `Agent` / `Task` tool (`isolation: "worktree"`, `model: <tier_model>`).
- **Codex CLI / Pi / Gemini CLI / Cursor:** Use native subagent spawning if available; otherwise execute each worktree sequentially with a fresh sub-session.

## Tandem Execution Loop

1. **Prepare Staging Branch**
   ```bash
   git checkout -B pod/staging
   ```

2. **Wave 0 — Architecture, Sprint Plan & Infra (Parallel)**
   - Spawn fresh `pod-architect` (`complex` model): creates `CONTEXT_CAPSULE.md` (<=450 words), `ARCHITECTURE.md`, `API_CONTRACT.yaml`, `SPRINT_PLAN.md`, and Wave-labeled tickets via `.agents/skills/_shared/pod-tracker.py create`.
   - Spawn fresh `pod-infra` (`light` model): creates `docker-compose.yml`, `.env.example`, and free-tier `infra/main.tf`.
   - Wait for both to commit to `pod/staging`.

3. **Waves 1..N — Parallel Sprint Execution & Continuous Integration**
   - For each Sprint/Wave `N` (`1, 2, ...`):
     - Launch up to **3** fresh subagents in parallel, each in its own worktree (`git worktree add ../wt-<num> -b feat/issue-<num> pod/staging`) with its complexity-matched model.
     - Instruct each subagent to read ONLY:
       1. Its role skill (`pod-backend/SKILL.md` or `pod-frontend/SKILL.md`)
       2. `.agents/skills/_shared/CODING_GUIDELINES.md`
       3. `docs/pod/CONTEXT_CAPSULE.md`, `docs/pod/API_CONTRACT.yaml`, and `docs/pod/HANDOFF_LOG.md`
       4. Its single ticket details
     - When a dev subagent finishes, spawn a fresh `pod-qa` subagent (`light` model) in `../wt-<num>`.
     - **Dev ↔ QA Loop:** On failure, `pod-qa` bounces ONLY the last 40 error lines back to that dev subagent (max 3 attempts; escalate to `complex` model if attempt #2 fails). On pass, `pod-qa` updates the ticket via `pod-tracker.py` with **Key Summary + Inputs for Next Task** and `qa:passed`.
     - **Sprint Merge & Integration Test:** Merge `qa:passed` branches sequentially (`role:backend` first, then `role:frontend`) via `.agents/skills/_shared/worktree-merger.sh`, append concise handoff notes to `docs/pod/HANDOFF_LOG.md`, and run integration tests on `pod/staging` before Wave `N+1`.

4. **Release Wave & Customer UAT Handoff**
   - Spawn `pod-cicd` (`standard` model): finalizes multi-stage `Dockerfile`, CI/CD workflow, runs full tests, pushes `pod/staging`, and opens a Draft PR via `pod-tracker.py pr`.
   - Spawn `pod-sre` (`light` model): runs `.agents/skills/_shared/smoke-and-secret-scan.sh`, writes `docs/pod/RUNBOOK.md`, and posts verification summary on the PR/tickets.
   - **Call Customer for UAT:** Present the Draft PR/branch link, `docker compose up` instructions, verified flows, and any `blocked` items.
