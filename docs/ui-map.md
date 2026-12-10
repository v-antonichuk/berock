# UI map

| UI | URL / port | Manages | Status |
|---|---|---|---|
| Argo CD | `https://argocd.bedrock.avpit.net` | GitOps sync of cluster add-ons | live |
| Headlamp | `https://headlamp.bedrock.avpit.net` | Kubernetes cluster browsing | live |
| Traefik | ports 80/443 on `192.168.0.190` | Ingress routing | live (no dashboard exposed) |
| Cockpit | `https://192.168.0.190:9090` (LAN only) | Host: disks, services, logs | planned |
| Dockge | `:5001` (LAN only) | Compose stacks in `/opt/stacks` | planned |
| Grafana | `https://grafana.bedrock.avpit.net` | Metrics dashboards "Bedrock ..." | planned |

Console (TrueNAS-style host management app): separate later project, see ADR 0001.
