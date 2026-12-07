# claimtrack-gitops

Desired state for [ClaimTrack](https://github.com/parthjoshi1202/claimtrack) on Kubernetes.

- `charts/claimtrack/`: Helm chart (API Deployment + Service, Postgres StatefulSet with a PersistentVolume, Traefik Ingress)
- The DB Secret `claimtrack-db` is created by hand with kubectl and never stored in git.

```bash
helm lint charts/claimtrack
helm template claimtrack charts/claimtrack          # render without installing
helm install claimtrack charts/claimtrack -n claimtrack
```


- Tested with Argo CD v3.6.4 and Traefik chart 43.0.1 on kind.
- kind has no cloud load balancer, so an Ingress never gets a status address and Argo CD keeps it "Progressing", which blocks syncs and PostSync hooks. Fix on kind: a custom Ingress health check in argocd-cm (`resource.customizations.health.networking.k8s.io_Ingress`). Remove it on EKS, where the AWS Load Balancer Controller sets a real address.

Argo CD was stuck syncing. The status said it was waiting for the Ingress to be healthy. I found that Argo's Ingress health check needs a load balancer address, which kind doesn't provide, so I added a custom health check for the local environment, and noted it must be removed on EKS.