# claimtrack-gitops

Desired state for [ClaimTrack](https://github.com/parthjoshi1202/claimtrack) on Kubernetes.

- `charts/claimtrack/`: Helm chart (API Deployment + Service, Postgres StatefulSet with a PersistentVolume, Traefik Ingress)
- The DB Secret `claimtrack-db` is created by hand with kubectl and never stored in git.

```bash
helm lint charts/claimtrack
helm template claimtrack charts/claimtrack          # render without installing
helm install claimtrack charts/claimtrack -n claimtrack
```

## Argo CD (GitOps)
`argocd/claimtrack-app.yml` defines the Argo CD Application: it renders `charts/claimtrack` from the `main` branch into the `claimtrack` namespace, with automated sync, prune and self-heal. The Helm post-install/upgrade hook (migration Job) runs as an Argo CD PostSync hook.

Bootstrap (once): `kubectl apply -f argocd/claimtrack-app.yml`. Everything after that is a git commit.

## Drills
- **C: change through git.** Changed `replicas` in values.yaml, pushed, and Argo scaled the Deployment. No kubectl.
- **D: self-heal.** `kubectl scale --replicas=5` was reverted to 2 within seconds; a deleted Service was recreated.
- **E: bad deploy and rollback.** Pushed a non-existent image tag: one pod hit ErrImagePull, old pods kept serving (`maxUnavailable: 0`). Rolled back with `git revert` + push; both commits stay in history.

## Notes
- Self-heal also reverts manual hotfixes during incidents: fix through git, or pause auto-sync deliberately.
- The UI Rollback button is disabled with auto-sync on; rollback = `git revert`.
- Argo CD polls git about every 3 minutes; use Refresh (or a webhook) for faster syncs.
- Tested with Argo CD v3.6.4 and Traefik chart 43.0.1 on kind.
- kind has no cloud load balancer, so an Ingress never gets a status address and Argo CD keeps it "Progressing", which blocks syncs and PostSync hooks. Fix on kind: a custom Ingress health check in argocd-cm (`resource.customizations.health.networking.k8s.io_Ingress`). Remove it on EKS, where the AWS Load Balancer Controller sets a real address.
- Argo CD was stuck syncing. The status said it was waiting for the Ingress to be healthy. I found that Argo's Ingress health check needs a load balancer address, which kind doesn't provide, so I added a custom health check for the local environment, and noted it must be removed on EKS.
## How a change reaches the cluster
1. A PR is merged to `main` in [claimtrack](https://github.com/parthjoshi1202/claimtrack).
2. GitHub Actions builds a linux/amd64 image, pushes `ghcr.io/parthjoshi1202/claimtrack:<commit sha>`, and commits the new tag to `charts/claimtrack/values.yaml` here (author: github-actions[bot]).
3. Argo CD sees the commit and syncs; the migration Job runs as a PostSync hook.

CI never touches the cluster (pull-based deployment). The bot pushes with a fine-grained token scoped to this repo only (contents: read/write).
