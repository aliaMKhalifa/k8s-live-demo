#!/usr/bin/env bash
# Takes a cluster from "broken" to "everything running".
# Use it to build the backup cluster, or to catch up if the live part fails.
# Usage: scripts/03-finish-cluster.sh [name]      (default: demo)
set -euo pipefail
cd "$(dirname "$0")/.."
source versions.env
name="${1:-demo}"
ctx="kind-${name}"

if ! kubectl --context "$ctx" -n kube-system get ds cilium >/dev/null 2>&1; then
  cilium install --context "$ctx" --version "$CILIUM_VERSION" --values cilium-values.yaml
fi
cilium status --context "$ctx" --wait
for d in $(kubectl --context "$ctx" -n argocd get deploy -o name); do
  kubectl --context "$ctx" -n argocd rollout status "$d" --timeout=5m
done
kubectl --context "$ctx" -n argocd rollout status statefulset/argocd-application-controller --timeout=5m
kubectl --context "$ctx" apply -f argocd/application.yaml
echo "Waiting for the app to be deployed from Git"
for _ in $(seq 60); do
  if kubectl --context "$ctx" -n demo get deploy web >/dev/null 2>&1; then break; fi
  sleep 3
done
kubectl --context "$ctx" -n demo rollout status deploy/web --timeout=3m
echo "Cluster ${name} is complete."
