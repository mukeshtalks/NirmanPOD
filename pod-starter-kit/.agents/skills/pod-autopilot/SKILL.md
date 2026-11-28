---
name: pod-autopilot
description: >-
  Opt-in entry point for NirmanPod (Autonomous Full-Stack Pod). Activate ONLY when the
  user explicitly asks to use NirmanPod / pod-autopilot in their prompt,
  or when a referenced .md file explicitly instructs using this Pod system.
  Collects VCS, Tracker, and Model Routing setup, captures docs/MVP.md,
  initializes tracking, and hands off to pod-em.
---

# Pod Autopilot (Opt-In Bootstrap & Platform Setup)

Only run this skill when explicitly requested in the user's prompt or in a referenced `.md` file.

1. **Persist MVP Specification**
   - Extract the MVP/PRD specification from the user's prompt or referenced `.md` file and write it cleanly to `docs/MVP.md` (if not already present).

2. **One-Time Platform & Model Setup Intake (Skip if `docs/pod/POD_CONFIG.json` exists)**
   - If `docs/pod/POD_CONFIG.json` does not exist, ask the user (using `ask_question` when available) for:
     1. **VCS Provider:** `github` | `bitbucket` | `azure_repos` | `local`
     2. **Issue / Sprint Tracker:** `github` | `jira` | `azure_devops` | `local`
     3. **Project Coordinates:** Repo/workspace/project key (e.g., `jira_project_key`, `bitbucket_workspace`/`bitbucket_repo_slug`, or `azdo_org`/`azdo_project`).
     4. **Model Routing Mode:**
        - `auto` *(Recommended)* — automatically selects `pro` (complex architecture/security), `inherit` (standard dev/CI), and `flash` (lightweight QA/infra/SRE).
        - `custom` — user specifies model names for `complex`, `standard`, and `light` tiers.
        - `inherit` — all subagents use the current session's default model.
   - Save non-secret settings to `docs/pod/POD_CONFIG.json`, for example:
     ```json
     {
       "vcs": "github",
       "tracker": "github",
       "model_routing": "auto",
       "models": {
         "complex": "pro",
         "standard": "inherit",
         "light": "flash"
       }
     }
     ```
     *(Never store tokens or passwords in `POD_CONFIG.json`.)*

3. **Initialize Git, Remote & Tracking**
   - Initialize Git on `main` if not already a repo (`git init -b main && git add docs/MVP.md docs/pod/POD_CONFIG.json && git commit -m "docs: initialize MVP and Pod config"`).
   - Initialize `docs/pod/HANDOFF_LOG.md` (`# Pod Handoff Log\n`).
   - If `vcs == "github"` and no remote exists, create the repo (`gh repo create ... --source=. --push`) and run `bash .agents/skills/_shared/gh-project-sync.sh`.
   - For Bitbucket/Jira/Azure DevOps, verify the required CLI/env vars are set; if missing, ask the user to export them before proceeding.

4. **Hand Off to Engineering Manager (`pod-em`)**
   - Read and execute `.agents/skills/pod-em/SKILL.md` to run Wave 0 through UAT autonomously.
