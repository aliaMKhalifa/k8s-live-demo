#!/usr/bin/env bash
# After a rehearsal: puts app/ in Git back to the starting point and rebuilds the demo cluster.
set -euo pipefail
cd "$(dirname "$0")/.."
git rm -rq --ignore-unmatch app
rm -rf app
git checkout -q start -- app
git add app
if git diff --cached --quiet; then echo "Git is already at the starting point."
else git commit -q -m "Reset demo"; fi
git push -q origin main
scripts/02-create-cluster.sh demo
