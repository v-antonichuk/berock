# Ansible bootstraps the cluster, Argo CD owns the add-ons

Ansible installs k3s, Helm, namespaces, in-cluster secrets and Argo CD, then applies one app-of-apps. Argo CD syncs Traefik, cert-manager, OpenEBS ZFS-LocalPV, kube-prometheus-stack, Headlamp and ServiceMonitors from `k8s/` in the GitHub repo. Rejected: Ansible installing add-ons with Helm (two owners per release fight) and Helm-then-adopt (fragile idempotency). Consequence: the cluster cannot finish bootstrapping until the repo is pushed and Argo CD can read it (deploy key if private).

Amended: ingress-nginx became Traefik (ADR 0003); OpenEBS ZFS-LocalPV stays, backed by the SSD pool `apps` (ADR 0004).

Amended by ADR 0006: kube-prometheus-stack is dropped; Prometheus runs on the host.
