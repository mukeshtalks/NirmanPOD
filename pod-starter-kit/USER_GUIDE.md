# NirmanPod — Detailed User Guide & Prompt Cookbook

Welcome to **NirmanPod** (the Autonomous Full-Stack Pod starter bundle). This guide explains how to install NirmanPod into any project, how the 8-agent delivery lifecycle works, and exact prompts & examples you can copy-paste.

---

## 1. Prerequisites (One-Time Machine Setup)

Before running the Pod on a project, make sure these tools are installed:

| Tool | Purpose | Check Command |
| :--- | :--- | :--- |
| **Git** (`>= 2.20`) | Branches & isolated parallel worktrees (`git worktree`) | `git --version` |
| **GitHub CLI (`gh`)** | Auto-creates repo, labels, Sprint milestones, Issues, GitHub Project, Draft PR | `gh --version` |
| **Docker & Compose** | Local full-stack parity & SRE `/health` smoke tests | `docker compose version` |
| **Python 3** | Runs `openapi-validator.py` & backend tooling | `python3 --version` |

### Authenticate Your VCS & Issue Tracker
On first run, `pod-autopilot` asks you to choose your **VCS** (`GitHub`, `Bitbucket`, `Azure Repos`, or `Local`) and **Issue Tracker** (`GitHub Issues & Projects`, `Jira`, `Azure DevOps Boards`, or `Local Markdown`), and saves non-secret settings to `docs/pod/POD_CONFIG.json`.

- **GitHub:** `gh auth login` (and `gh auth refresh -s project` for GitHub Projects)
- **Jira:** Export `JIRA_BASE_URL`, `JIRA_EMAIL`, and `JIRA_API_TOKEN`
- **Bitbucket:** Export `BITBUCKET_TOKEN` (or `BITBUCKET_USERNAME` + `BITBUCKET_APP_PASSWORD`)
- **Azure DevOps:** Run `az login` and `az devops configure --defaults organization=... project=...`

---

## 2. Installing the Bundle into a Project

The Pod is **opt-in and project-specific**—it never runs automatically in unrelated projects.

### Option A: Interactive Project Setup (Recommended)
Run `setup.sh` (with or without a target path) to interactively choose your **VCS**, **Issue Tracker**, **Project Coordinates**, and **Model Routing** preferences:
```bash
/path/to/pod-starter-kit/setup.sh /path/to/your-new-project
```
*(Or pass `--yes` after the path for non-interactive defaults: GitHub + `auto` model routing.)*

This saves your choices to `docs/pod/POD_CONFIG.json` and copies:
- `AGENTS.md` (plus `CLAUDE.md` & `GEMINI.md` symlinks for Claude Code & Gemini CLI)
- `.agents/skills/` (plus `.claude/skills` & `.gemini/skills` symlinks — works across Antigravity, Codex CLI, Pi, Claude Code, Gemini CLI, Cursor & Windsurf)
- `docs/MVP.template.md`

### Model Selection (Auto by Complexity or User-Configured)
During `pod-autopilot` setup (saved in `docs/pod/POD_CONFIG.json`), you can choose:
- **`auto` (Recommended):** Automatically routes tasks by complexity (`pro` for `pod-architect` & complex RBAC/security; `inherit` for standard `pod-backend`/`pod-frontend`/`pod-cicd`; `flash` for `pod-infra`/`pod-qa`/`pod-sre` & simple CRUD).
- **`custom`:** Define your own models for `complex`, `standard`, and `light` in `docs/pod/POD_CONFIG.json`.
- **`inherit`:** Use your current session's default model for everything.

### Option B: Global Skills Only (No Auto-Trigger)
If you want the 9 skills available across your machine in `~/.gemini/config/skills/` while still **only** running when you explicitly ask:
```bash
/path/to/pod-starter-kit/setup.sh --global-skills
```

### Option C: Manual Copy
```bash
cp -R /path/to/pod-starter-kit/. /path/to/your-new-project/
```
> **Important:** On macOS/Linux, `.agents/` is a hidden directory. Always include the trailing `/.` when copying with `cp -R`.

---

## 3. How the Autonomous Lifecycle Works

```text
[1. Customer provides MVP (Prompt or docs/MVP.md)]
        │
        ▼
[2. pod-autopilot] ──► Saves docs/MVP.md, initializes Git & GitHub repo,
        │              syncs wave/role labels, milestones & GitHub Project
        ▼
[3. Wave 0 (Parallel)]
    ├── pod-architect ─► CONTEXT_CAPSULE.md (<=450 words), ARCHITECTURE.md,
    │                    API_CONTRACT.yaml (OpenAPI 3.0), SPRINT_PLAN.md, GitHub Issues
    └── pod-infra     ─► docker-compose.yml, .env.example, infra/main.tf (free-tier)
        │
        ▼
[4. Waves 1..N (Max 3 parallel Git worktrees per Sprint)]
    ├── pod-backend / pod-frontend (isolated ../wt-<num> on feat/issue-<num>)
    └── pod-qa ──► Runs unit tests, linters & contract checks
          ├── FAIL: Bounces last 40 log lines to Dev (max 3 retries)
          ├── CONTRACT ISSUE: Escalates to pod-architect
          └── PASS: Labels qa:passed → merges into pod/staging + Integration Tests
        │
        ▼
[5. Release Wave & UAT Handoff]
    ├── pod-cicd ─► Multi-stage Dockerfile, .github/workflows/ci-cd.yml, Draft PR
    └── pod-sre  ─► Secret scan, Docker Compose smoke test, docs/pod/RUNBOOK.md
        │
        ▼
[6. Customer UAT] ──► Pod presents Draft PR, preview steps & verified checklist
```

### Escalation Policy (No Unnecessary Interruptions)
- **Normal flow:** Agents coordinate autonomously from Wave 0 through SRE verification.
- **Fresh Subagent per Feature:** `pod-em` launches a **new** subagent (`invoke_subagent`) for every ticket so context windows stay small and clean, while keeping all agents context-aware via `CONTEXT_CAPSULE.md`, `HANDOFF_LOG.md`, and structured ticket comments (**Key Summary + Inputs for Next Task**).
- **Coding & Security Standards:** Every dev and QA subagent enforces `.agents/skills/_shared/CODING_GUIDELINES.md` (DRY, small functions, strict typing, parameterized queries, no hardcoded secrets).
- **Architect escalation:** Triggered automatically if a backend/frontend ticket reveals a missing or conflicting endpoint in `API_CONTRACT.yaml`.
- **Human escalation:** The Pod **only** pauses for you if an issue hits `blocked` (3 failed QA attempts) or requires missing external credentials/API keys—otherwise it calls you only when **UAT is ready**.

---

## 4. Copy-Paste Prompts & Examples

### Example 1: Trigger via Chat Prompt (Full-Stack SaaS)
> ```text
> Use pod-autopilot to build this MVP:
>
> Project: ClinicFlow (Appointment & Patient Portal)
> Tech Stack:
> - Backend: Python FastAPI, SQLAlchemy, PostgreSQL, JWT auth
> - Frontend: Next.js (App Router), TypeScript, Tailwind CSS
> - Infra: Docker Compose locally, GCP Cloud Run (free-tier caps)
>
> User Roles:
> - admin: manage doctors, clinics, and view all appointments
> - doctor: view assigned schedule and update appointment notes
> - patient: book, reschedule, and cancel own appointments
>
> Core Features:
> 1. Auth: signup, login, /me profile, role-based access control
> 2. Doctor directory & availability slots
> 3. Appointment booking, cancellation, and status updates
> 4. Health & readiness endpoints (/health, /ready)
> ```

### Example 2: Trigger via Chat Prompt (Mobile + API)
> ```text
> Use pod-autopilot to build this MVP:
>
> Project: ExpenseSplit
> Tech Stack:
> - Backend: Node.js (Express/Fastify) + PostgreSQL + Prisma
> - Frontend: Flutter (mobile + web)
>
> Roles: member, group_admin
> Features:
> 1. Email/password JWT login & registration
> 2. Create expense groups and invite members
> 3. Add expenses with equal or custom split percentages
> 4. Balance summary endpoint showing who owes whom
> ```

### Example 3: Trigger via `.md` Specification File
1. Copy `docs/MVP.template.md` to `docs/MVP.md` (or write your own detailed PRD in `docs/MVP.md`).
2. Include this line near the top of `docs/MVP.md`:
   ```markdown
   > **Execution Mode:** Use `pod-autopilot` (Autonomous Full-Stack Pod) to build this MVP.
   ```
3. Send this prompt in Antigravity:
   > ```text
   > Read docs/MVP.md and execute it using the Autonomous Full-Stack Pod.
   > ```

### Example 4: Resume or Run Individual Pod Stages
If you want to run or resume a specific phase manually:

- **Run only Architecture & Sprint Planning:**
  > `Run pod-architect on docs/MVP.md to generate CONTEXT_CAPSULE.md, ARCHITECTURE.md, API_CONTRACT.yaml, SPRINT_PLAN.md, and GitHub issues.`
- **Resume Sprint execution from Wave 2:**
  > `Use pod-em to execute all open wave:2 issues on pod/staging.`
- **Run QA on the current branch/worktree:**
  > `Run pod-qa on issue #4 and update the GitHub issue label.`
- **Finalize CI/CD, Draft PR, and SRE verification:**
  > `Run pod-cicd to merge qa:passed branches and open the Draft PR, then run pod-sre to complete secret scans, smoke tests, and docs/pod/RUNBOOK.md.`

---

## 5. Generated Project Artifacts

After a full Pod run, your repository will contain:

```text
your-project/
├── AGENTS.md                        # Opt-in rule (symlinked to CLAUDE.md & GEMINI.md)
├── docs/
│   ├── MVP.md                       # Your original MVP spec
│   └── pod/
│       ├── POD_CONFIG.json          # VCS, tracker & model routing preferences (no secrets)
│       ├── CONTEXT_CAPSULE.md       # <= 450-word shared context for all agents
│       ├── ARCHITECTURE.md          # System architecture & security boundaries
│       ├── API_CONTRACT.yaml        # OpenAPI 3.0 contract (single source of truth)
│       ├── SPRINT_PLAN.md           # Wave/Sprint breakdown & file ownership
│       ├── HANDOFF_LOG.md           # Compact cross-wave summary log
│       └── RUNBOOK.md               # Smoke test results, env vars & rollback commands
├── backend/                         # API, models, RBAC, unit/integration tests
├── frontend/                        # UI, typed API client, mock fixtures, tests
├── infra/
│   └── main.tf                      # Free-tier Terraform (Cloud Run / OCI ARM)
├── docker-compose.yml               # Local full-stack environment
├── .env.example                     # Required environment variables (no secrets)
├── Dockerfile                       # Multi-stage non-root production build
└── .github/workflows/ci-cd.yml      # Automated lint, test & staging deploy
```

---

## 6. Troubleshooting

- **Pod didn't trigger when I pasted an MVP:**
  - Verify `AGENTS.md` and `.agents/skills/` exist in the workspace root.
  - Because the Pod is opt-in, make sure your prompt explicitly mentions `pod-autopilot` (or your `.md` file has the `Use pod-autopilot` directive).
- **GitHub Issues / Draft PR failed:**
  - Run `gh auth status`. If not logged in, run `gh auth login`.
  - If GitHub Projects board creation is skipped, run `gh auth refresh -s project` (Milestones + Wave labels still work without it).
- **`openapi-validator.py` complains `CONTEXT_CAPSULE.md` is too long:**
  - Ask `pod-architect` to trim `docs/pod/CONTEXT_CAPSULE.md` to `<= 450` words.
- **Leftover Git worktrees after a manual stop:**
  - Run `git worktree list` and `git worktree prune` to clean up stale worktrees.

---

## 7. Cross-IDE & Agent Compatibility

| IDE / Coding Agent | Support | How It Loads |
| :--- | :---: | :--- |
| **Google Antigravity** | Native | Reads `AGENTS.md` + `.agents/skills/`; runs parallel `invoke_subagent` waves |
| **OpenAI Codex CLI / Pi** | Native | Reads `AGENTS.md` + `.agents/skills/*/SKILL.md` |
| **Claude Code** | Symlinked | `setup.sh` links `CLAUDE.md` → `AGENTS.md` & `.claude/skills` → `.agents/skills` |
| **Gemini CLI** | Symlinked | `setup.sh` links `GEMINI.md` → `AGENTS.md` & `.gemini/skills` → `.agents/skills` |
| **Cursor / Windsurf** | Native | Reads `AGENTS.md` and `.agents/skills/` |
