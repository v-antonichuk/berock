# UI map

| UI | URL / port | Manages | Status |
|---|---|---|---|
| Argo CD | `https://argocd.bedrock.avpit.net` | GitOps sync of cluster add-ons | live |
| Headlamp | `https://headlamp.bedrock.avpit.net` | Kubernetes cluster browsing | live |
| Traefik | ports 80/443 on `<node-ip>` | Ingress routing | live (no dashboard exposed) |
| Console | `https://<node-ip>:8443` (LAN only) | Datasets, shares, NAS users, snapshots, server stats, cluster status | planned (ADR 0005) |
| Dockge | `:5001` (LAN only) | Compose stacks in `/opt/stacks` | planned |
| Prometheus | `127.0.0.1:9090` on the Node (not exposed) | Metrics behind the Console | planned (ADR 0006) |
| Grafana | `https://grafana.bedrock.avpit.net` | Optional deep-dive dashboards | optional |

Console: Go app in its own repo, installed by Ansible; ownership split in ADR 0005.
