# Bedrock: task and status

Reproducible, idempotent setup of a single-site homelab on bare-metal Debian 13 (i7-6700, 31 GB RAM): NAS, Docker host, Kubernetes, monitoring. Configured only by Ansible from the Control node (the operator's Mac). Terms: `CONTEXT.md`. Decisions: `docs/adr/`. Layout: `docs/storage-layout.md`.

## Names

| Item | Value |
|---|---|
| Repo | `bedrock` (GitHub remote is currently `v-antonichuk/berock`) |
| Node | `bedrock-01` (LAN IP, NIC and admin user in gitignored `host_vars`); next `bedrock-02`... |
| Cluster | `bedrock-k8s`; namespaces `bedrock-system` (platform), `bedrock-apps` (workloads) |
| Domain | `<service>.bedrock.avpit.net`, answered by the LAN resolver |
| Service account | `bedrock`, UID/GID 1500, no login, owns app data only |
| Secrets | generated on the Node into `/root/.bedrock-secrets` (0600), never in Git |
| Config | `inventory/group_vars/all/{main,versions}.yml`; real host values in gitignored `inventory/host_vars/bedrock-01.yml` (repo is public) |

## Decisions (changes from the original brief marked *)

| Area | Decision |
|---|---|
| Execution* | Ansible push from the Control node, not bash scripts; `--check --diff` replaces `--dry-run`; solo trunk-based, direct pushes to `main`, tag + CHANGELOG per push |
| Bootstrap | Debian 13 minimal installed by hand; admin user with key + `NOPASSWD` sudo; `bootstrap` role hardens SSH only after a key is confirmed |
| Safety | `site.yml` never creates or wipes a disk. Pool/disk creation = opt-in playbooks with by-id paths, plan output, typed confirmation, refusal of mounted/pooled disks |
| Storage* | OS SSD `nvme1n1` (OS only). Apps SSD `nvme0n1` = ZFS pool `apps` at `/mnt/apps`: all Docker, k3s, Prometheus and app data. HDD `sda` = ZFS pool `data` at `/mnt/data`: media and backups only |
| Layout | TrueNAS-style under `/mnt`; engine internals hidden/root-only in `/mnt/apps/.engine`; `bedrock` owns only `appdata` and `stacks` |
| Docker | Docker CE from the signed Docker repo, pinned, `zfs` storage driver on `apps/engine/docker` (overlay2 unsupported on ZFS) |
| k3s | Single node, `--cluster-init`, Traefik and local-storage disabled, data dir on `apps/engine/k3s`, kubelet dir on the apps pool; overlayfs verified working on this ZFS |
| Ingress* | Traefik via Argo CD (ingress-nginx retired Mar 2026), ADR 0003 |
| Add-ons | Ansible bootstraps k3s, Helm, namespaces, Argo CD, root app. Argo CD owns Traefik, cert-manager, OpenEBS ZFS-LocalPV, Headlamp, kube-state-metrics. Data-bearing apps sync manually, `prune: false` |
| TLS | Self-signed CA ClusterIssuer by default; Let's Encrypt DNS-01 switch later (DNS provider unknown) |
| Host UI* | No Cockpit. The Console: own Go web app (separate repo, installed by Ansible) for datasets, shares, NAS users, snapshots, server stats and cluster status. Ownership split by object, ADR 0005 |
| Monitoring* | Prometheus + Alertmanager on the host (systemd), exporters on the host, kube-state-metrics in the cluster; no kube-prometheus-stack, ADR 0006 |
| Stacks | Ansible installs Dockge only; stack contents are the operator's |
| NAS | Samba named users (passwords set by hand with `smbpasswd`), NFS to the LAN with `root_squash`, no guest access |
| Backups | sanoid snapshots; nightly local `syncoid` from `apps` to `data/backups/apps`; remote `syncoid_target` unset (warns loudly) |
| Alerts | One SMTP relay for Alertmanager and smartd; password placed by hand |
| Versions | One file `versions.yml`; Renovate PRs, no auto-merge; `make update-versions` for checksums |

## Deliverables

Legend: [x] done and verified on the Node, [~] written, not applied or only partly verified, [ ] not started.

**1. Setup (Ansible roles)**
- [x] `preflight`, `bootstrap`, `service_account`, `base` (packages, unattended-upgrades, smartd, NUT stub), `firewall` (UFW, LAN-only SSH)
- [x] `zfs` (OpenZFS 2.3.9 DKMS, ARC 8 GiB), `zfs_datasets` (per pool), pools `data` (adopted) and `apps` (created)
- [x] `docker` (verified: zfs driver, root on apps pool, container runs), `sanoid`
- [~] `apps_backup` (timer enabled; the first nightly run has not happened)
- [x] `nas` (Samba SMB3 445, NFSv4 2049, LAN-only UFW; verified listening/exports; no users yet, so no login test)
- [ ] NUT configured (needs UPS model); `syncoid_target`; SMTP relay

**2. UIs**
- [x] Console v0.1.1 read-only (`bedrock-console` repo; `console` role; :8443 LAN-only, Bedrock CA cert; overview, storage, shares, cluster). ADR 0007, `docs/runbooks/console.md`
- [ ] Console writes: privileged helper, dataset/share CRUD, NAS users, snapshot policies, cluster actions (ADR 0005)
- [~] `docs/ui-map.md` (Argo CD, Headlamp, Console live). [ ] Dockge, optional Grafana

**3. Host metrics**
- [x] Prometheus 3.16 on the host with node_exporter, zfs_exporter, smartctl_exporter and dockerd metrics (pinned, checksummed, `127.0.0.1` only, labels `cluster`, `node`)
- [ ] Alertmanager and alert rules (pool, scrub, SMART, NVMe wear, disk >80%, load, memory, failed units, NotReady): placeholders only (`bedrock_smtp_*`, `/etc/prometheus/rules/bedrock.yml`), waiting for the SMTP relay

**4. Kubernetes monitoring**
- [x] Host Prometheus scrapes k3s (one registry) and cAdvisor with a read-only token. [~] kube-state-metrics via Argo CD. [ ] Traefik, cert-manager, Argo CD, OpenEBS metrics

**5. Cluster**
- [x] `helm`, `k3s`, `argocd` roles applied: node Ready, six Argo apps Synced/Healthy, CA issuer, StorageClass `bedrock-zfs`, HTTPS to Argo CD and Headlamp
- [x] `make smoke-test` passes (Ingress reachable, PVC is a ZFS dataset, cleanup); kubeconfig is 0600; `docs/runbooks/cluster-access.md`
- [x] Docker + k3s coexistence: FORWARD policy DROP, yet pod DNS, Service-by-name and egress work

**6. Add a node**
- [ ] `add-node.sh`-equivalent playbook (agent or server), removal, storage caveat docs, VM test procedure (state what is untested)

**Quality bar**
- [x] yamllint, ansible-lint (production profile), `--syntax-check`, idempotency (second apply = 0 changes)
- [~] `helm template` for all charts; `kubeconform`, shellcheck/shfmt, Molecule not yet in place (shellcheck is not installed locally)
- [ ] README quick start complete, Mermaid architecture diagram, runbooks: pool degraded, node join, k3s upgrade, restore from snapshot
- [x] Reboot test passes (`playbooks/reboot-test.yml`: pools, mounts, services, Docker driver, DOCKER-USER, node Ready, Argo apps; about 80 s). [x] Root password locked

## Rules

- Never wipe, partition or create a pool outside the opt-in playbooks; read-only inspection first.
- Every role warns loudly and skips when its prerequisite is missing; silent skipping is a bug.
- Check mode must run clean on a fresh Node (guard tasks that need packages or files not yet present).
- Pin versions (and checksums or key fingerprints) in `versions.yml`; verify downloads.
- Tests: say plainly what was not verified. Docker, k3s, ZFS, UFW and hardware are only verifiable on the Node.
- No secrets, real IPs or host values in Git (public repo).

## Known risks and open items

| Item | Detail |
|---|---|
| No redundancy | Both pools are single disks; until `syncoid_target` is set, losing `sda` loses its snapshots and the replicated copy of app data |
| k3s on ZFS | overlayfs works in practice (manual test, then real pods and PVCs); k3s docs do not document ZFS; fallback is an ext4 zvol for containerd |
| Docker + UFW | `DOCKER-USER` drops new non-LAN connections to published ports (applied; k3s chains run first, smoke test passes); IPv6 not covered (Docker IPv6 off) |
| DNS and TLS | LAN resolver and DNS provider unknown; names resolve only once the operator adds the wildcard record |
| Repo name | Remote is spelled `berock`; rename on GitHub if unintended |
| OS SSD wear | `nvme1n1` is 10% worn; add SMART wear and `/home`, `/var` usage alerts |

## How to run

`make setup` once; `make ping`; `make check` (dry run); `make apply`; a second `make apply` must report 0 changes. Opt-in destructive steps: `playbooks/zfs-create-pool.yml`, `playbooks/apps-pool-create.yml`.
