#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARG1="${1:-}"
ARG2="${2:-}"

usage() {
  cat << 'EOF'
Usage:
  ./setup.sh                         Interactive setup (prompts for target project & preferences)
  ./setup.sh /path/to/your-project   Interactive setup into the specified project directory
  ./setup.sh /path/to/project --yes  Non-interactive install using defaults (GitHub + auto model routing)
  ./setup.sh --global-skills         Install Pod skills into ~/.gemini/config/skills/ (no global auto-trigger)
EOF
}

check_prereqs() {
  echo ""
  echo "Checking prerequisites:"
  for cmd in git gh docker python3; do
    if command -v "$cmd" >/dev/null 2>&1; then
      echo "  [OK] $cmd"
    else
      echo "  [MISSING] $cmd"
    fi
  done

  if command -v gh >/dev/null 2>&1; then
    if gh auth status >/dev/null 2>&1; then
      echo "  [OK] gh authenticated"
    else
      echo "  [ACTION NEEDED] Run 'gh auth login' (or configure Jira/Bitbucket/Azure env vars)"
    fi
  fi
}

if [ "$ARG1" = "-h" ] || [ "$ARG1" = "--help" ]; then
  usage
  exit 0
fi

if [ "$ARG1" = "--global-skills" ]; then
  GLOBAL_SKILLS="$HOME/.gemini/config/skills"
  mkdir -p "$GLOBAL_SKILLS"
  cp -R "$SCRIPT_DIR/.agents/skills/"* "$GLOBAL_SKILLS/"
  chmod +x "$GLOBAL_SKILLS/_shared/"*.sh "$GLOBAL_SKILLS/_shared/"*.py
  echo "✅ Installed all 9 Pod skills + _shared helpers into: $GLOBAL_SKILLS"
  echo "   (No global AGENTS.md was added, so skills only run when explicitly requested.)"
  check_prereqs
  exit 0
fi

# Determine target directory
if [ -n "$ARG1" ]; then
  TARGET_DIR="$ARG1"
else
  read -r -p "Target project directory [$(pwd)]: " TARGET_DIR
  TARGET_DIR="${TARGET_DIR:-$(pwd)}"
fi

# Defaults
VCS="github"
TRACKER="github"
MODEL_ROUTING="auto"
MODEL_COMPLEX="pro"
MODEL_STANDARD="inherit"
MODEL_LIGHT="flash"
EXTRA_JSON=""

if [ "$ARG2" != "--yes" ]; then
  echo ""
  echo "=== NirmanPod — Interactive Setup ==="
  echo ""
  echo "1) Choose Source Control (VCS):"
  echo "   1) GitHub (default)"
  echo "   2) Bitbucket"
  echo "   3) Azure Repos"
  echo "   4) Local Git only"
  read -r -p "Select [1-4] (default 1): " vcs_choice
  case "${vcs_choice:-1}" in
    1) VCS="github" ;;
    2) VCS="bitbucket" ;;
    3) VCS="azure_repos" ;;
    4) VCS="local" ;;
    *) VCS="github" ;;
  esac

  echo ""
  echo "2) Choose Issue & Sprint Tracker:"
  echo "   1) GitHub Issues & Projects (default)"
  echo "   2) Jira"
  echo "   3) Azure DevOps Boards"
  echo "   4) Local Markdown (docs/pod/BACKLOG.md)"
  read -r -p "Select [1-4] (default 1): " trk_choice
  case "${trk_choice:-1}" in
    1) TRACKER="github" ;;
    2) TRACKER="jira" ;;
    3) TRACKER="azure_devops" ;;
    4) TRACKER="local" ;;
    *) TRACKER="github" ;;
  esac

  if [ "$VCS" = "bitbucket" ]; then
    read -r -p "Bitbucket workspace slug: " bb_ws
    read -r -p "Bitbucket repository slug: " bb_slug
    EXTRA_JSON="${EXTRA_JSON},
  \"bitbucket_workspace\": \"${bb_ws}\",
  \"bitbucket_repo_slug\": \"${bb_slug}\""
  fi

  if [ "$TRACKER" = "jira" ]; then
    read -r -p "Jira Project Key (e.g. MVP): " jira_key
    EXTRA_JSON="${EXTRA_JSON},
  \"jira_project_key\": \"${jira_key}\""
  fi

  if [ "$VCS" = "azure_repos" ] || [ "$TRACKER" = "azure_devops" ]; then
    read -r -p "Azure DevOps Organization URL (e.g. https://dev.azure.com/myorg): " az_org
    read -r -p "Azure DevOps Project Name: " az_proj
    EXTRA_JSON="${EXTRA_JSON},
  \"azdo_org\": \"${az_org}\",
  \"azdo_project\": \"${az_proj}\""
  fi

  echo ""
  echo "3) Choose Model Selection Mode:"
  echo "   1) Auto by task complexity (Recommended: pro / inherit / flash)"
  echo "   2) Inherit session default model for all agents"
  echo "   3) Custom models per complexity tier"
  read -r -p "Select [1-3] (default 1): " mdl_choice
  case "${mdl_choice:-1}" in
    1) MODEL_ROUTING="auto" ;;
    2)
      MODEL_ROUTING="inherit"
      MODEL_COMPLEX="inherit"
      MODEL_STANDARD="inherit"
      MODEL_LIGHT="inherit"
      ;;
    3)
      MODEL_ROUTING="custom"
      read -r -p "   Complex tier model (architect, security) [pro]: " c_mdl
      read -r -p "   Standard tier model (backend, frontend, cicd) [inherit]: " s_mdl
      read -r -p "   Light tier model (qa, infra, sre) [flash]: " l_mdl
      MODEL_COMPLEX="${c_mdl:-pro}"
      MODEL_STANDARD="${s_mdl:-inherit}"
      MODEL_LIGHT="${l_mdl:-flash}"
      ;;
    *) MODEL_ROUTING="auto" ;;
  esac
fi

mkdir -p "$TARGET_DIR/.agents/skills" "$TARGET_DIR/docs/pod" "$TARGET_DIR/.claude" "$TARGET_DIR/.gemini"

cp "$SCRIPT_DIR/AGENTS.md" "$TARGET_DIR/AGENTS.md"
cp -R "$SCRIPT_DIR/.agents/skills/"* "$TARGET_DIR/.agents/skills/"
cp "$SCRIPT_DIR/docs/MVP.template.md" "$TARGET_DIR/docs/MVP.template.md"

cat << JSON_EOF > "$TARGET_DIR/docs/pod/POD_CONFIG.json"
{
  "vcs": "${VCS}",
  "tracker": "${TRACKER}",
  "model_routing": "${MODEL_ROUTING}",
  "models": {
    "complex": "${MODEL_COMPLEX}",
    "standard": "${MODEL_STANDARD}",
    "light": "${MODEL_LIGHT}"
  }${EXTRA_JSON}
}
JSON_EOF

chmod +x "$TARGET_DIR/.agents/skills/_shared/"*.sh "$TARGET_DIR/.agents/skills/_shared/"*.py

# Cross-agent compatibility symlinks
ln -sf "AGENTS.md" "$TARGET_DIR/CLAUDE.md"
ln -sf "AGENTS.md" "$TARGET_DIR/GEMINI.md"
ln -sfn "../.agents/skills" "$TARGET_DIR/.claude/skills"
ln -sfn "../.agents/skills" "$TARGET_DIR/.gemini/skills"

echo ""
echo "✅ Installed NirmanPod into: $TARGET_DIR"
echo "   Saved preferences to: $TARGET_DIR/docs/pod/POD_CONFIG.json"
echo "   Compatible with: Antigravity, Codex CLI, Pi, Claude Code, Gemini CLI, Cursor & Windsurf"
check_prereqs
echo ""
echo "Next steps:"
echo "  1. Open $TARGET_DIR in your preferred AI IDE / CLI."
echo "  2. Trigger via prompt: 'Use pod-autopilot to build this MVP: ...'"
echo "     OR fill out docs/MVP.template.md -> docs/MVP.md and say: 'Read docs/MVP.md and execute it.'"
