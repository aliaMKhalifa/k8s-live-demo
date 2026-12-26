#!/usr/bin/env bash
# Keeps the three web pages reachable. Run in its own terminal; stop with Ctrl+C.
# It retries by itself, so start it any time after the CNI is installed.
# Usage: scripts/04-open-uis.sh [name]      (default: demo)
set -uo pipefail
ctx="kind-${1:-demo}"
trap 'trap - INT TERM EXIT; kill 0' INT TERM EXIT
forward() { # namespace service ports
  while true; do
    kubectl --context "$ctx" -n "$1" port-forward "svc/$2" "$3" >/dev/null 2>&1
    sleep 2
  done
}
forward argocd argocd-server 8080:443 &
forward demo web 9898:80 &
forward kube-system hubble-ui 12000:80 &
echo "Argo CD   https://localhost:8080   (user: admin)"
echo "App       http://localhost:9898"
echo "Hubble    http://localhost:12000"
wait
