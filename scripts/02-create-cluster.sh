#!/usr/bin/env bash
# Creates a cluster with NO CNI, applies Argo CD (it stays Pending), and pre-pulls images.
# Usage: scripts/02-create-cluster.sh [name]      (default: demo)
set -euo pipefail
cd "$(dirname "$0")/.."
source versions.env
name="${1:-demo}"
ctx="kind-${name}"

kind delete cluster --name "$name" 2>/dev/null || true
kind create cluster --name "$name" --image "$NODE_IMAGE" --config kind.yaml

echo "== Applying Argo CD ${ARGOCD_VERSION}"
manifest="$(mktemp)"
trap 'rm -f "$manifest"' EXIT
# IfNotPresent makes the nodes use the images we pull below instead of the venue Wi-Fi.
curl -fsSL "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml" \
  | sed 's/imagePullPolicy: Always/imagePullPolicy: IfNotPresent/' > "$manifest"
kubectl --context "$ctx" create namespace argocd
kubectl --context "$ctx" apply -n argocd --server-side -f "$manifest" >/dev/null

echo "== Pre-pulling images (a few minutes the first time)"
images=$( {
  sed -n 's/^ *image: *//p' "$manifest"
  cilium install --context "$ctx" --version "$CILIUM_VERSION" --values cilium-values.yaml --dry-run \
    | sed -n 's/^ *\(- \)\{0,1\}image: *//p'
  echo "$APP_IMAGE"
} | tr -d "\"'" | sort -u )
case "$images" in
  *quay.io/cilium/cilium:*) ;;
  *) echo "Could not list the Cilium images. Check that helm.cilium.io is reachable, then rerun." >&2; exit 1 ;;
esac
for node in $(kind get nodes --name "$name"); do
  for image in $images; do
    echo "   ${node}  ${image%%@*}"
    docker exec "$node" crictl pull "$image" >/dev/null
  done
done

echo
kubectl --context "$ctx" get nodes
echo "Ready. NotReady nodes are correct here: the CNI is installed live."
