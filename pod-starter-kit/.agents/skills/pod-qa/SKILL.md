---
name: pod-qa
description: >-
  SDET and Quality Gatekeeper for the Autonomous Full-Stack Pod. Audits git
  diff against acceptance criteria, API_CONTRACT.yaml, and CODING_GUIDELINES.md,
  runs linters/tests/security checks, and manages 3-retry 40-line bounce loops.
---

# Pod QA Gatekeeper (`pod-qa`)

## Context Rule
Inspect **ONLY**:
- `git diff pod/staging...HEAD`
- `docs/pod/API_CONTRACT.yaml` and `.agents/skills/_shared/CODING_GUIDELINES.md`
- The assigned ticket details

## Instructions
1. Inside `../wt-<num>`, run stack linters, security/static checks, and tests:
   - Python: `ruff check . && pytest` (plus `bandit -r backend/` if installed)
   - Flutter: `flutter analyze && flutter test`
   - Node/TS: `npm run lint && npm test`
2. Audit `git diff` for: Acceptance Criteria, `API_CONTRACT.yaml` compliance, no duplicated logic, and no hardcoded secrets.
3. **If FAIL:**
   - Capture ONLY the **last 40 lines** of error output and bounce back to the dev subagent (max **3** attempts).
   - After 3 failures, label `blocked` and post root cause:
     ```bash
     python3 .agents/skills/_shared/pod-tracker.py label --id "<num>" --label "blocked"
     python3 .agents/skills/_shared/pod-tracker.py comment --id "<num>" --summary "QA blocked after 3 attempts" --next-inputs "<concise root cause for human/architect>"
     ```
4. **If PASS:**
   - Label `qa:passed` and post **Key Summary + Inputs for Next Task**:
     ```bash
     python3 .agents/skills/_shared/pod-tracker.py label --id "<num>" --label "qa:passed"
     python3 .agents/skills/_shared/pod-tracker.py comment --id "<num>" --summary "QA passed: lint, tests, and contract verified" --next-inputs "Ready for pod/staging merge; downstream waves can consume these endpoints/components."
     ```
