#!/usr/bin/env bash
# After "git push": asks Argo CD to pull, and retries until your commit is live.
set -uo pipefail
cd "$(dirname "$0")/.." || exit
ctx="kind-${1:-demo}"
want="$(git rev-parse HEAD)"
app() { kubectl --context "$ctx" -n argocd get app web -o jsonpath="$1" 2>/dev/null; }
echo "Waiting for commit ${want:0:7}"
for i in $(seq 1 90); do
  if [ $((i % 5)) -eq 1 ]; then
    kubectl --context "$ctx" -n argocd annotate app web argocd.argoproj.io/refresh=normal --overwrite >/dev/null
  fi
  if [ "$(app '{.status.sync.revision}')" = "$want" ] && [ "$(app '{.status.sync.status}')" = Synced ]; then
    echo; echo "Done: ${want:0:7} is live."; exit 0
  fi
  printf '.'; sleep 2
done
echo; echo "Not synced after 3 minutes. Last message from Argo CD:"
app '{range .status.conditions[*]}{.message}{"\n"}{end}'
exit 1
