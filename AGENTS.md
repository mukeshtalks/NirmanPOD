# NirmanPod — Autonomous Full-Stack Pod (Opt-In Only)

Do **NOT** run NirmanPod automatically by default.

Only activate the `pod-autopilot` skill (`.agents/skills/pod-autopilot/SKILL.md`) when **one** of these explicit opt-in conditions is met:
1. **Explicit Prompt:** The user explicitly asks in the chat prompt to use NirmanPod (e.g., `"use NirmanPod"`, `"use pod-autopilot"`, or `"use @pod-autopilot"`).
2. **Explicit `.md` File Directive:** A project markdown file referenced by the user (such as `docs/MVP.md`, `PRD.md`, or `README.md`) explicitly states to use `NirmanPod` or `pod-autopilot`.

When activated:
- Persist the MVP specification into `docs/MVP.md`, initialize Git + GitHub Project tracking, and hand off to `pod-em`.
- Enforce strict token economy: every agent must read `docs/pod/CONTEXT_CAPSULE.md` (<=450 words / <600 tokens) and `docs/pod/API_CONTRACT.yaml` rather than scanning unrelated directories.
