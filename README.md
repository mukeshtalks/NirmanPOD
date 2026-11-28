<p align="center">
  <img src="./assets/logo.svg" alt="NirmanPOD Logo" width="96" height="96" />
</p>

# NirmanPOD — Autonomous Full-Stack Pod

**NirmanPOD** is an opt-in, cross-IDE multi-agent software delivery system ("Autonomous Full-Stack Pod") that takes a product MVP specification and autonomously architects, implements, tests, containerizes, and prepares it for customer User Acceptance Testing (UAT).

---

## About This Repository

NirmanPOD packages a coordinated **8-agent engineering pod** (plus an opt-in bootstrapper) as portable agent skills and deterministic helper scripts. It is designed to work across major AI coding IDEs and CLIs—including **Google Antigravity**, **Claude Code**, **Gemini CLI**, **OpenAI Codex CLI**, **Cursor**, **Windsurf**, and **Pi**—and stays **strictly opt-in** so it never triggers automatically on unrelated work.

This repository contains:
- **Root `.agents/skills/` & `AGENTS.md`** — The active NirmanPOD skill definitions and opt-in ruleset.
- **`pod-starter-kit/`** — A self-contained, distributable starter bundle with an interactive `setup.sh` installer to drop NirmanPOD into any new or existing project.

---

## What It Does

When explicitly activated (`use NirmanPod`, `use pod-autopilot`, or via a directive in `docs/MVP.md`), NirmanPOD runs a structured, token-efficient delivery lifecycle:

1. **Intake & Project Setup (`pod-autopilot`)**
   - Captures your MVP specification into `docs/MVP.md`.
   - Configures VCS (`GitHub`, `Bitbucket`, `Azure Repos`, or `Local`), Issue Tracker (`GitHub Issues & Projects`, `Jira`, `Azure DevOps Boards`, or `Local Markdown`), and complexity-based model routing (`docs/pod/POD_CONFIG.json`).
   - Initializes Git, labels, milestones, and `HANDOFF_LOG.md`.

2. **Wave 0 — Architecture & Infrastructure (Parallel)**
   - **`pod-architect`**: Produces a compact `CONTEXT_CAPSULE.md` (`<= 450` words), `ARCHITECTURE.md`, `API_CONTRACT.yaml` (OpenAPI 3.0 single source of truth), `SPRINT_PLAN.md`, and wave-labeled tickets.
   - **`pod-infra`**: Generates `docker-compose.yml`, `.env.example`, and free-tier-capped Terraform (`infra/main.tf`).

3. **Waves 1..N — Feature Implementation & QA**
   - **`pod-em` (Engineering Manager)**: Spawns a fresh isolated subagent and Git worktree (`max 3` parallel per Sprint) for each ticket, routing tasks to complexity-matched models (`pro` / `inherit` / `flash`).
   - **`pod-backend` & `pod-frontend`**: Implement DB models, RBAC middleware, REST endpoints, responsive UI screens, typed API clients, and unit/component tests adhering to `CODING_GUIDELINES.md` and `API_CONTRACT.yaml`.
   - **`pod-qa`**: Audits git diffs against acceptance criteria and contracts, runs linters/tests/security checks, and enforces a bounded 3-retry (40-line log) bounce loop before merging into `pod/staging`.

4. **Release Wave & Customer UAT**
   - **`pod-cicd`**: Merges `qa:passed` branches sequentially, builds multi-stage non-root `Dockerfile`s, configures CI/CD workflows (`.github/workflows/ci-cd.yml`), and opens a Draft PR.
   - **`pod-sre`**: Runs secret scans (`smoke-and-secret-scan.sh`), executes Docker Compose `/health` smoke tests, writes `docs/pod/RUNBOOK.md`, and hands off to you for UAT.

---

## Repository Structure

```text
NirmanPOD/
├── AGENTS.md                  # Opt-in activation rules
├── README.md                  # Project overview (this file)
├── .agents/skills/            # Pod skills & shared helper scripts
│   ├── _shared/               # CODING_GUIDELINES.md, pod-tracker.py, openapi-validator.py, etc.
│   ├── pod-autopilot/         # Opt-in bootstrapper
│   ├── pod-em/                # Engineering Manager & worktree orchestrator
│   ├── pod-architect/         # System & API architect
│   ├── pod-infra/             # Docker Compose & Terraform
│   ├── pod-backend/           # Backend & API engineer
│   ├── pod-frontend/          # Frontend & mobile engineer
│   ├── pod-qa/                # SDET & quality gatekeeper
│   ├── pod-cicd/              # CI/CD & release engineer
│   └── pod-sre/               # SRE, security & smoke tests
└── pod-starter-kit/           # Distributable starter bundle + setup.sh
    ├── README.md
    ├── USER_GUIDE.md
    ├── setup.sh
    └── docs/MVP.template.md
```

---

## Quick Start

Install NirmanPOD into any new project using the starter kit:

```bash
./pod-starter-kit/setup.sh /path/to/your-new-project
```

For full walkthroughs, credential setup, and copy-paste MVP prompts, see [pod-starter-kit/USER_GUIDE.md](./pod-starter-kit/USER_GUIDE.md).

---

## License

Licensed under the [MIT License](./LICENSE).
