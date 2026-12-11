# Portainer Business Edition as the UI for user apps

The operator wants to pick an app from a catalog and deploy it. Argo CD cannot browse OCI chart registries, and a catalog page in the Console (ADR 0008 follow-up) is weeks of work. The operator holds a Portainer license.

Decision: Portainer Business Edition (chart 245.5.0, image `portainer-ee:2.45.5`, pinned) runs in `bedrock-system`, deployed by Argo CD from `k8s/apps/portainer.yaml`. It is reachable only through Traefik at `portainer.bedrock.<domain>` with a `bedrock-ca` certificate (service `ClusterIP`, no NodePorts); its data lives on `bedrock-zfs-retain`. The license is entered in the Portainer UI, never stored in Git. Ownership: Argo CD and Git own the platform; Portainer owns apps installed through it; `k8s/apps/user/` (ADR 0008) stays available for apps that should be rebuildable from Git.

Rejected: Portainer for the platform (loses rebuild from Git); a Console catalog page now (cost); Headlamp App Catalog (Helm-only, unclear in-cluster support).

Consequences: Portainer-installed apps are not in Git; recovery relies on the Portainer volume and app volumes (sanoid snapshots, nightly syncoid). Portainer's service account is cluster-admin, so its login is effectively root on the cluster. On first start Portainer allows the admin account to be created for 5 minutes, then locks; restart the pod to reopen the window. The host Docker engine is attached through a Portainer agent (`roles/portainer_agent`, pinned by digest) on the host network at port 9001: pods reach it (ufw allows `10.42.0.0/16`), the LAN does not. Agent and server share `AGENT_SECRET`, generated on the Node into `/root/.bedrock-secrets/portainer-agent` and handed to the cluster as Secret `portainer-agent-secret`. Do not apply Portainer's in-cluster agent manifest from its wizard: its LoadBalancer publishes cluster-admin on LAN port 9001 past ufw and captures the host agent's port; the in-cluster Portainer manages this cluster as environment `local`. Dropping Dockge or Headlamp is a separate decision.

Update (ADR 0010): cluster apps from public charts now go through Console → Apps; Portainer stays for host Docker and ad-hoc work.
