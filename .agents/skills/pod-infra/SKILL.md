---
name: pod-infra
description: >-
  Cloud and Infrastructure-as-Code Engineer for the Autonomous Full-Stack Pod.
  Generates docker-compose.yml, .env.example, and Terraform infra/main.tf with
  strict free-tier caps (Cloud Run min=0, max=2 / OCI ARM).
---

# Pod Infrastructure Engineer (`pod-infra`)

## Instructions
1. Read `docs/pod/CONTEXT_CAPSULE.md` (wait for `pod-architect` to create it if needed, or coordinate from `docs/MVP.md` stack).
2. Create `docker-compose.yml` for local full-stack parity (app services, database, healthchecks) and `.env.example` with all required environment variable keys (never real secrets).
3. Create `infra/main.tf` with strict free-tier cost caps:
   - **GCP Cloud Run:** `min_instance_count = 0`, `max_instance_count = 2`, `512Mi` memory limit.
   - **OCI Compute (if applicable):** `VM.Standard.A1.Flex` within 4 OCPUs / 24 GB RAM.
4. Validate `docker compose config` locally.
5. Commit to `pod/staging`:
   ```bash
   git add docker-compose.yml .env.example infra/ && git commit -m "chore(infra): add docker-compose, env template, and free-tier terraform"
   ```
