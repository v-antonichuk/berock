# UI map

| UI | URL / port | Manages | Status |
|---|---|---|---|
| Argo CD | `https://argocd.bedrock.avpit.net` | GitOps sync of cluster add-ons | live |
| Headlamp | `https://headlamp.bedrock.avpit.net` | Kubernetes cluster browsing | live |
| Portainer BE | `https://portainer.bedrock.avpit.net` | App catalog and installs for user apps (cluster as `local`; host Docker via agent `<node-ip>:9001`) | live (ADR 0009) |
| Traefik | ports 80/443 on `<node-ip>` | Ingress routing | live (no dashboard exposed) |
| Console | `https://<node-ip>:8443` (LAN only) | Server stats, pools, datasets (create, edit, delete), NAS users, shares (read-only), disks, cluster status; shares and snapshot policies next (ADR 0005) | live, `docs/runbooks/console.md` |
| Dockge | `:5001` (LAN only) | Compose stacks in `/opt/stacks` | planned |
| Prometheus | `ssh -L 9090:127.0.0.1:9090 <admin>@<node-ip>`, then `http://localhost:9090` | Metrics (host, ZFS, SMART, Docker, k3s); later behind the Console | live, not exposed (ADR 0006) |
| Grafana | `https://grafana.bedrock.avpit.net` | Optional deep-dive dashboards | optional |

Console: Go app in its own repo, installed by Ansible; ownership split in ADR 0005.
