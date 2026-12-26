# Kubernetes live demo kit

From a broken cluster to GitOps in 60 minutes, on one laptop. The presenter guide has the full script.

| Pinned component | Version |
|---|---|
| Kubernetes (kind node) | 1.36.4 |
| Cilium | 1.20.6 |
| Argo CD | 3.6.7 |
| Demo app (podinfo) | 6.17.0 |

You need Docker, kind 0.33 or newer, kubectl, the `cilium` and `hubble` CLIs, git and curl.
On Windows, run everything inside WSL2.

## Setup

1. Create an empty **public** GitHub repo, for example `k8s-live-demo`.
2. In this folder, run:

```bash
scripts/00-check.sh
scripts/01-configure-repo.sh https://github.com/YOU/k8s-live-demo.git
```

3. Build the backup cluster first, then the demo cluster:

```bash
scripts/02-create-cluster.sh backup
scripts/03-finish-cluster.sh backup
scripts/02-create-cluster.sh demo     # stays broken on purpose
```

After each rehearsal, `scripts/05-reset.sh` resets Git and rebuilds the demo cluster.
Both clusters follow the same Git repo, so the backup always matches what you pushed.

## Files

| Path | Purpose |
|---|---|
| `app/` | The folder Argo CD watches |
| `policies/` | Copied into `app/` during part 4 |
| `argocd/application.yaml` | Applied live in part 3 |
| `cilium-values.yaml` | Turns on Hubble when Cilium is installed |
| `versions.env` | Pinned versions |

## Clean up

```bash
kind delete cluster --name demo
kind delete cluster --name backup
```
