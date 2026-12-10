# App catalogs for user services: TrueCharts and bjw-s through Argo CD

The operator wants an Unraid-style catalog to install services in the cluster. Unraid Community Applications are Docker XML templates and cannot feed Argo CD; they stay a reference for Dockge compose files.

Decision: Argo CD registers two public Helm OCI repositories as declarative Secrets in `k8s/platform/repositories.yaml`: TrueCharts (`oci.trueforge.org/truecharts`, the largest self-hosted app catalog) and bjw-s (`ghcr.io/bjw-s-labs/helm`, `app-template` for any image). User services are Applications in `k8s/apps/user/`, synced by `user-apps`, in AppProject `apps`. That project allows only those two sources plus this repo, only namespaces `bedrock-apps` and `app-*`, and no cluster-scoped objects except Namespace. Chart versions are pinned; TrueCharts has moved registries and bumped every chart's major version, so updates are deliberate. Private repositories get their Secret from Ansible out of `/root/.bedrock-secrets`, never from Git.

Rejected: Unraid CA templates in the cluster (Docker-only format); unpinned or automatically updated charts; user services in project `default` (no limits on sources or namespaces).

Consequences: services are installed by committing an Application (later the Console can write the same file; app definitions hold no host values, so ADR 0005's no-commit rule does not apply). The `platform` app syncs manually, so a repository change needs a Sync. App data uses StorageClass `bedrock-zfs-retain`: with the default `bedrock-zfs` (`reclaimPolicy: Delete`), deleting a PVC destroys its dataset together with its sanoid snapshots. A retained volume stays until removed by hand (`kubectl delete pv`, then `zfs destroy`).
