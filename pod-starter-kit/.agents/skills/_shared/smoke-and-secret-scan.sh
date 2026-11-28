#!/usr/bin/env bash
set -euo pipefail

echo "Running secret pattern scan..."
if git grep -En "(AKIA[0-9A-Z]{16}|mongodb\+srv://[^'\"\$]+:[^'\"\$]+@|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----)" -- ':!*.md' ':!.env.example' ':!install_auto_pod.sh'; then
  echo "CRITICAL: Hardcoded secret detected!" >&2
  exit 1
fi

if command -v gitleaks >/dev/null 2>&1; then
  echo "Running gitleaks..."
  gitleaks detect --no-git --source . || {
    echo "CRITICAL: gitleaks detected potential secrets!" >&2
    exit 1
  }
fi

if [ -f "docker-compose.yml" ]; then
  echo "Running Docker Compose smoke test..."
  docker compose up -d --build
  sleep 5
  docker compose ps
  if command -v curl >/dev/null 2>&1; then
    for port in 8000 8080 3000; do
      if curl -fsS "http://localhost:${port}/health" >/dev/null 2>&1; then
        echo "Health check passed on port ${port}"
      fi
    done
  fi
  docker compose down
fi

echo "SRE_GATE_PASSED"
