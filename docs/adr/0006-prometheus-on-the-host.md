# Prometheus runs on the host, not in the cluster

Host monitoring must keep working when k3s is down, which is when it matters most, and the Console needs one metrics API for its charts. kube-prometheus-stack on one node adds a second Prometheus, an operator and about 1.5 GB of RAM.

Decision: Prometheus and Alertmanager run as systemd services on the host from pinned, checksummed binaries, listening on `127.0.0.1`, with data on `apps/engine/prometheus` (15-day retention plus a size cap). Exporters: node_exporter (with its ZFS collector), zfs_exporter (pool health, scrubs), smartctl_exporter (including NVMe wear), dockerd's built-in `metrics-addr`. Cluster metrics: the host Prometheus scrapes kubelet and cAdvisor with a read-only ServiceAccount token, plus kube-state-metrics deployed by Argo CD. Grafana is optional and reads the same Prometheus. Rejected: kube-prometheus-stack (see above); VictoriaMetrics (lighter, but the operator chose the standard tool).

k3s serves apiserver, etcd and kubelet metrics from one registry, so one `k3s` job scrapes `:10250` and latency histogram buckets are dropped (about 45k series). Prometheus data mounts at `/var/lib/prometheus` (dataset `apps/engine/prometheus`) because `.engine` is `0700`.

Consequences: supersedes the kube-prometheus-stack plan in ADR 0002 and ADR 0004 (Prometheus data is a host dataset, not a PVC). Alerts reach anyone only after the SMTP relay is configured. The Console queries `127.0.0.1:9090`; nothing exposes Prometheus to the LAN.
