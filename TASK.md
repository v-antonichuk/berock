# Bedrock: task and status

Reproducible, idempotent setup of a single-site homelab on bare-metal Debian 13 (i7-6700, 31 GB RAM): NAS, Docker host, Kubernetes, monitoring. Configured only by Ansible from the Control node (the operator's Mac). Terms: `CONTEXT.md`. Decisions: `docs/adr/`. Layout: `docs/storage-layout.md`.

## Names

| Item | Value |
|---|---|
| Repo | `bedrock` (GitHub remote is currently `v-antonichuk/berock`) |
| Node | `bedrock-01` (`192.168.0.190`, NIC `enp0s31f6`, admin user `avp`); next `bedrock-02`... |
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
| Add-ons | Ansible bootstraps k3s, Helm, namespaces, Argo CD, root app. Argo CD owns Traefik, cert-manager, OpenEBS ZFS-LocalPV, kube-prometheus-stack, Headlamp. Data-bearing apps sync manually, `prune: false` |
| TLS | Self-signed CA ClusterIssuer by default; Let's Encrypt DNS-01 switch later (DNS provider unknown) |
| Host UI* | Stock Cockpit + `cockpit-storaged` only (no 45Drives plugins). A TrueNAS-style management app (the Console) is a separate later project, read-only first, Ansible-backed |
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
- [ ] `nas` (Samba, NFS) and their firewall rules
- [ ] Docker/k3s iptables interaction test and documented fix
- [ ] NUT configured (needs UPS model); `syncoid_target`; SMTP relay

**2. UIs**
- [ ] Cockpit :9090 (LAN-firewalled), Dockge, Grafana dashboards "Bedrock ...", `docs/ui-map.md`

**3. Host metrics**
- [ ] node_exporter, ZFS exporter, smartctl_exporter, cAdvisor/Docker metrics (pinned, checksummed, bound to the LAN IP, labelled `cluster=bedrock-k8s`, `node=bedrock-01`), scrape config, alert rules (pool, scrub, SMART, disk >80%, load, memory, failed units, NotReady)

**4. Kubernetes monitoring**
- [ ] kube-prometheus-stack values (resource limits, 15d retention + size cap, PVCs on `bedrock-zfs`), ServiceMonitors (Traefik, cert-manager, Argo CD, OpenEBS, sample app)

**5. Cluster**
- [~] `helm`, `k3s`, `argocd` roles; `k8s/` apps, values, platform (CA issuer, StorageClass `bedrock-zfs`): lint and `helm template` pass, dry run clean, **nothing applied to the Node**
- [ ] `make smoke-test` (Ingress reachable, PVC is a ZFS dataset, cleanup), kubeconfig export docs

**6. Add a node**
- [ ] `add-node.sh`-equivalent playbook (agent or server), removal, storage caveat docs, VM test procedure (state what is untested)

**Quality bar**
- [x] yamllint, ansible-lint (production profile), `--syntax-check`, idempotency (second apply = 0 changes)
- [~] `helm template` for all charts; `kubeconform`, shellcheck/shfmt, Molecule not yet in place
- [ ] README quick start complete, Mermaid architecture diagram, runbooks: pool degraded, node join, k3s upgrade, restore from snapshot
- [ ] Reboot test (pools, mounts, Docker, k3s come back); change the root password (still a temporary value)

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
| k3s on ZFS | overlayfs passed a manual test (mount, write, whiteout, rename) but k3s docs do not document ZFS; fallback is an ext4 zvol for containerd |
| Docker + UFW | Docker bypasses UFW; `DOCKER-USER` rules and the FORWARD-policy check are still to do |
| DNS and TLS | LAN resolver and DNS provider unknown; names resolve only once the operator adds the wildcard record |
| Repo name | Remote is spelled `berock`; rename on GitHub if unintended |
| OS SSD wear | `nvme1n1` is 10% worn; add SMART wear and `/home`, `/var` usage alerts |

## How to run

`make setup` once; `make ping`; `make check` (dry run); `make apply`; a second `make apply` must report 0 changes. Opt-in destructive steps: `playbooks/zfs-create-pool.yml`, `playbooks/apps-pool-create.yml`.
