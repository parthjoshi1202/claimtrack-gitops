# claimtrack-gitops

Desired state for [ClaimTrack](https://github.com/parthjoshi1202/claimtrack) on Kubernetes.

- `charts/claimtrack/`: Helm chart (API Deployment + Service, Postgres StatefulSet with a PersistentVolume, Traefik Ingress)
- The DB Secret `claimtrack-db` is created by hand with kubectl and never stored in git.

```bash
helm lint charts/claimtrack
helm template claimtrack charts/claimtrack          # render without installing
helm install claimtrack charts/claimtrack -n claimtrack
```
Next: Argo CD watches this repo and keeps the cluster in sync with it.