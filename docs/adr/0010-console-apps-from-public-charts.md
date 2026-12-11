# Console Apps page deploys public charts through a fenced Argo CD project

The operator wants to pick apps from public chart repositories and deploy them from the Console (one dashboard), with Argo CD keeping them in sync. ADR 0009 chose Portainer because a Console catalog was costly; Argo CD 3.x's native `oci://` sources and Applications in any namespace make it small.

Decision: the Console (v0.4, bedrock-console ADR 0003) writes Argo CD Applications into namespace `bedrock-catalog`; its ServiceAccount may change only Applications there and the ConfigMap `catalog-repos` (repository list, seeded once by the `console` role with bjw-s and TrueCharts, then owned by the Console). Argo CD watches `bedrock-catalog` (`application.namespaces`). AppProject `catalog` is the only project with `sourceNamespaces: [bedrock-catalog]`: any public source, destinations `app-*` only, cluster-scoped objects limited to Namespace. A MutatingAdmissionPolicy forces Pod Security `baseline` (warn `restricted`) on every `app-*` namespace; a ValidatingAdmissionPolicy refuses LoadBalancer and NodePort services there, because servicelb publishes them on the LAN past UFW. Both apply to `app-*` namespaces from any source, including project `apps` (ADR 0008).

Rejected: Portainer as the only app UI (no Argo CD drift correction; kept for host Docker and ad-hoc work); Console commits to this public repo (GitHub write token on the Node, public values); repository Secrets for OCI registries (native `oci://` needs none for public charts).

Consequences: apps needing privileged pods, host paths, host networking or LAN ports go through Git into `bedrock-apps` (ADR 0008). Deleting an app deletes its volumes; data survives only on `bedrock-zfs-retain`. Supersedes the catalog part of ADR 0009.
