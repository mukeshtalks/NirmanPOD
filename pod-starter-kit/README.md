# NirmanPod — Autonomous Full-Stack Pod Starter Kit

A self-contained, **opt-in**, cross-IDE multi-agent Pod bundle (**NirmanPod**). Copy or install it into any new project to enable the 8-agent Full-Stack Pod (`pod-autopilot` + `pod-em` + `pod-architect`, `pod-infra`, `pod-backend`, `pod-frontend`, `pod-qa`, `pod-cicd`, `pod-sre`) **only when you explicitly request it**.

- **Supported IDEs / Agents:** Google Antigravity, OpenAI Codex CLI, Pi, Claude Code, Gemini CLI, Cursor, and Windsurf.
- **Supported VCS & Trackers:** GitHub, Bitbucket, Jira, Azure DevOps, or Local Git + Markdown.
- **Model Routing:** Auto-selected by task complexity (`pro` / `inherit` / `flash`), custom-configured, or session-inherited.

> **Full Guide & Prompt Cookbook:** See [USER_GUIDE.md](./USER_GUIDE.md) for detailed architecture, multi-platform credentials, full-stack & mobile MVP examples, stage-by-stage prompts, and troubleshooting.

---

## 1. Folder Contents

```text
pod-starter-kit/
├── AGENTS.md                        # Opt-in rule (does NOT run by default)
├── README.md                        # Quick start & overview
├── USER_GUIDE.md                    # Detailed user guide, examples & prompt cookbook
├── setup.sh                         # Interactive installer (sets POD_CONFIG.json & IDE symlinks)
├── docs/
│   └── MVP.template.md              # Starter MVP template with opt-in directive
└── .agents/
    └── skills/
        ├── _shared/                 # Deterministic helpers & standards
        │   ├── CODING_GUIDELINES.md # DRY, security, typing & test standards
        │   ├── gh-project-sync.sh   # GitHub labels, milestones & Project sync
        │   ├── openapi-validator.py # Validates CONTEXT_CAPSULE.md (<=450w) & OpenAPI
        │   ├── pod-tracker.py       # Unified GitHub / Jira / Bitbucket / Azure DevOps adapter
        │   ├── smoke-and-secret-scan.sh
        │   └── worktree-merger.sh
        ├── pod-autopilot/SKILL.md   # Opt-in bootstrapper & platform intake
        ├── pod-em/SKILL.md          # Engineering Manager (fresh subagent + model router)
        ├── pod-architect/SKILL.md   # Context capsule + OpenAPI + Sprint Plan + tickets
        ├── pod-infra/SKILL.md       # docker-compose + .env.example + free-tier Terraform
        ├── pod-backend/SKILL.md     # Backend models, RBAC, endpoints, tests
        ├── pod-frontend/SKILL.md    # Frontend UI, typed API client, tests
        ├── pod-qa/SKILL.md          # Diff audit, security/tests, 3-retry 40-line bounce
        ├── pod-cicd/SKILL.md        # Sequential merge, Dockerfile, CI/CD, Draft PR
        └── pod-sre/SKILL.md         # Secret scan, smoke test, RUNBOOK.md
```

---

## 2. How to Add This to Any New Project

### Method 1: Interactive `setup.sh` (Recommended)
Run `setup.sh` to interactively choose your **VCS**, **Issue Tracker**, **Project Coordinates**, and **Model Routing** preferences (saved to `docs/pod/POD_CONFIG.json`), copy hidden `.agents/` files, and create `CLAUDE.md` / `GEMINI.md` compatibility symlinks:

```bash
./setup.sh /path/to/your-new-project
```

*(Pass `--yes` after the path for non-interactive defaults, or `--global-skills` to install only the skills into `~/.gemini/config/skills/` without a global auto-trigger.)*

### Method 2: Manual Copy
```bash
cp -R pod-starter-kit/. /path/to/your-new-project/
```
*(Note: `.agents/` is hidden on macOS/Linux—always include `/.`.)*

### Prerequisites
- `git`, `docker`, `python3`
- **GitHub:** `gh auth login` (plus `gh auth refresh -s project` for Projects)
- **Jira:** `JIRA_BASE_URL`, `JIRA_EMAIL`, `JIRA_API_TOKEN`
- **Bitbucket:** `BITBUCKET_TOKEN` (or `BITBUCKET_USERNAME` + `BITBUCKET_APP_PASSWORD`)
- **Azure DevOps:** `az login`

---

## 3. How to Trigger the Pod (Opt-In Only)

### Option A: Trigger Directly via Prompt
```text
Use pod-autopilot to build this MVP:

Product: Team Task Tracker
Stack: FastAPI + PostgreSQL backend, Next.js + Tailwind frontend
Roles: admin, member
Features:
1. JWT auth (signup, login, /me)
2. Projects & Tasks CRUD with status (todo, in_progress, done)
3. Admin can invite members; members can update assigned tasks
```

### Option B: Trigger via `.md` File
1. Copy `docs/MVP.template.md` to `docs/MVP.md` and fill in your product details (keep the `> **Execution Mode:** Use pod-autopilot...` line).
2. Prompt:
```text
Read docs/MVP.md and execute it as instructed.
```

---

## 4. What Happens When Activated

1. **`pod-autopilot`** saves `docs/MVP.md`, loads/collects `docs/pod/POD_CONFIG.json`, initializes Git & `HANDOFF_LOG.md`, and syncs your tracker.
2. **Wave 0 (`pod-architect` + `pod-infra` in parallel):** Creates `CONTEXT_CAPSULE.md` (`<= 450` words), `ARCHITECTURE.md`, `API_CONTRACT.yaml`, `SPRINT_PLAN.md`, Sprint tickets, `docker-compose.yml`, `.env.example`, and `infra/main.tf`.
3. **Waves 1..N (max 3 parallel worktrees, fresh subagent per ticket):**
   - Complexity-matched models (`pro` / `inherit` / `flash` or custom) implement backend/frontend tickets following `CODING_GUIDELINES.md`.
   - `pod-qa` runs lint, tests, and contract/security checks, bouncing up to 40 log lines on failure (max 3 retries), and posts **Key Summary + Inputs for Next Task** on the ticket before merging each Sprint into `pod/staging`.
4. **Release Wave & Customer UAT:** `pod-cicd` builds `Dockerfile` + CI/CD + Draft PR; `pod-sre` runs secret scans + Docker smoke tests and writes `docs/pod/RUNBOOK.md`, then calls you for **UAT**.
