# Demo commands, in order

Terminal A is for commands, B for watching, C for the web pages.
Run everything from inside this folder.

## Before the session (once)

```bash
scripts/00-check.sh
scripts/01-configure-repo.sh https://github.com/YOU/k8s-live-demo.git
scripts/02-create-cluster.sh backup
scripts/03-finish-cluster.sh backup
scripts/02-create-cluster.sh demo      # stays NotReady on purpose
```

After each rehearsal: `scripts/05-reset.sh`

Just before you start:

```bash
kubectl config use-context kind-demo
kubectl get nodes                      # must say NotReady
```

## Slide 4: broken cluster

```bash
kubectl get nodes
kubectl get pods -A
kubectl describe node demo-worker | grep -i cni
docker exec demo-worker ls -la /etc/cni/net.d
```

## Slide 8: demo 1, install the CNI

```bash
# Terminal B
kubectl get nodes -w

# Terminal A
cilium install --version 1.20.6 --values cilium-values.yaml
cilium status --wait
kubectl get pods -A -o wide
docker exec demo-worker ls /etc/cni/net.d
docker exec demo-worker ip -br link

# Terminal C: leave it running
scripts/04-open-uis.sh

# Terminal A: Argo CD password, user is admin
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
```

Pages: Argo CD https://localhost:8080, app http://localhost:9898, Hubble http://localhost:12000

## Slide 11: demo 2, deploy, release, break

```bash
kubectl apply -f argocd/application.yaml
kubectl get pods -n demo -o wide
```

In `app/web.yaml`, change `#34577c` to `#2e7d32` and `Version 1` to `Version 2`. Then:

```bash
git commit -am "Release version 2"
git push                               # then click Refresh in Argo CD
```

```bash
# Terminal B (stop the old watch with Ctrl+C first)
kubectl get deploy web -n demo -w

# Terminal A
kubectl scale deploy/web -n demo --replicas=5
kubectl delete deploy web -n demo
```

## Slide 14: demo 3, block, find, fix

```bash
# Works
kubectl exec -n demo deploy/client -- curl -s -m 3 http://web

# Block, then click Refresh in Argo CD
cp policies/default-deny.yaml app/
git add app && git commit -m "Block all incoming traffic" && git push

# Times out
kubectl exec -n demo deploy/client -- curl -s -m 3 http://web

# Find
hubble observe -P -n demo --verdict DROPPED --last 20

# Fix, then click Refresh in Argo CD
cp policies/allow-client.yaml app/
git add app && git commit -m "Allow client to reach web" && git push

# Works again
kubectl exec -n demo deploy/client -- curl -s -m 3 http://web
```

## If something fails

```bash
scripts/03-finish-cluster.sh demo      # catch up
kubectl config use-context kind-backup # or switch to the backup
scripts/04-open-uis.sh backup          # in terminal C, after Ctrl+C
```

## After the session

```bash
kind delete cluster --name demo
kind delete cluster --name backup
```
