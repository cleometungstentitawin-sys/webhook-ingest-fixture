#!/usr/bin/env bash
# Push current branch to cleometungstentitawin-sys using gh HTTPS (avoids SSH / personal keys).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
if ! gh auth status 2>/dev/null | grep -q 'Active account: true'; then
  echo "Run: gh auth switch -u cleometungstentitawin-sys"
  exit 1
fi
b="$(git branch --show-current)"
u="https://x-access-token:$(gh auth token)@github.com/cleometungstentitawin-sys/webhook-ingest-fixture.git"
git push "$u" "HEAD:refs/heads/${b}" "$@"