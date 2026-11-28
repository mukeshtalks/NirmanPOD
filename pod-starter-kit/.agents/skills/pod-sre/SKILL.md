---
name: pod-sre
description: >-
  SRE, Security, and Observability Engineer for the Autonomous Full-Stack Pod.
  Runs secret scans and Docker Compose smoke tests, writes docs/pod/RUNBOOK.md,
  and posts final verification results to the tracker/PR.
---

# Pod SRE & SecOps Engineer (`pod-sre`)

## Instructions
1. Execute the shared secret scan and Docker Compose smoke test:
   ```bash
   bash .agents/skills/_shared/smoke-and-secret-scan.sh
   ```
2. Generate `docs/pod/RUNBOOK.md` documenting:
   - Smoke-test & health-check results (`/health`, `/ready`)
   - Required environment variables (from `.env.example`)
   - Exact rollback commands (`gcloud run services update-traffic`, `firebase hosting:rollback`, or `docker compose down`)
3. Commit `docs/pod/RUNBOOK.md` to `pod/staging` and push (if remote configured):
   ```bash
   git add docs/pod/RUNBOOK.md && git commit -m "docs(sre): add operational runbook and verification" && git push
   ```
4. Post a final UAT-ready summary on the Draft PR (if GitHub) or `docs/pod/HANDOFF_LOG.md` confirming secret scan, smoke test, and `RUNBOOK.md`.
