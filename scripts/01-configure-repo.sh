#!/usr/bin/env bash
# Run once. Writes your GitHub URL into the Argo CD Application, then pushes the kit.
# Usage: scripts/01-configure-repo.sh https://github.com/you/k8s-live-demo.git
set -euo pipefail
cd "$(dirname "$0")/.."
url="${1:?Usage: $0 https://github.com/you/k8s-live-demo.git}"
sed "s|repoURL: .*|repoURL: ${url}|" argocd/application.yaml > argocd/application.tmp
mv argocd/application.tmp argocd/application.yaml
[ -d .git ] || git init -q
git add .
git diff --cached --quiet || git commit -q -m "Live demo starting point"
git branch -M main
git tag -f start >/dev/null
if git remote get-url origin >/dev/null 2>&1; then git remote set-url origin "$url"; else git remote add origin "$url"; fi
git push -u origin main
git push -f origin start
echo "Done. The repo must be public so Argo CD can read it without a password."
