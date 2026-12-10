# User services

Every `*.yaml` here is one Argo CD Application, synced by `user-apps` (ADR 0008).

| Rule | Value |
|---|---|
| `spec.project` | `apps` (never `default`) |
| Namespace | `app-<name>` with `CreateNamespace=true`, or `bedrock-apps` |
| Chart version | pinned; update on purpose (TrueCharts majors break) |
| Values | `k8s/values/user/<name>.yaml` |
| Storage | `storageClass: bedrock-zfs-retain` for app data (deleted PVC keeps data); default `bedrock-zfs` deletes it |

## Sources

| Repository | `repoURL` | `chart` |
|---|---|---|
| TrueCharts | `oci.trueforge.org/truecharts` | app name, e.g. `jellyfin` |
| bjw-s | `ghcr.io/bjw-s-labs/helm` | `app-template` (any image) |

List versions: `helm show chart oci://oci.trueforge.org/truecharts/<name>`.

## Template

```yaml
---
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: <name>
  namespace: bedrock-system
spec:
  project: apps
  sources:
    - repoURL: oci.trueforge.org/truecharts
      chart: <name>
      targetRevision: <version>
      helm:
        valueFiles:
          - $values/k8s/values/user/<name>.yaml
    - repoURL: https://github.com/v-antonichuk/berock.git
      targetRevision: main
      ref: values
  destination:
    server: https://kubernetes.default.svc
    namespace: app-<name>
  syncPolicy:
    syncOptions:
      - CreateNamespace=true
```

Add `automated: {prune: false, selfHeal: true}` under `syncPolicy` once the app works.
