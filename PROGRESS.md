# Progress

Status at v0.17.0 (10 Dec 2026). Plan and open items: `TASK.md`. History: `CHANGELOG.md`. Decisions: `docs/adr/`.

## Done and verified on `bedrock-01`

| Area | What exists | Evidence |
|---|---|---|
| Approach | Ansible push from the Mac (`make check` / `make apply`), solo trunk-based, CHANGELOG + tag per push, public repo with host values in gitignored `host_vars` | second `make apply` = 0 changes; lint (yamllint, ansible-lint production) and CI pass |
| Bootstrap | `preflight`, `bootstrap` (hostname, timezone, sudo, SSH hardening with key guard, root password locked), `service_account` (`bedrock`, UID 1500, no login), `base` (packages, unattended-upgrades, smartd, NUT stub) | `passwd -S root` = L; emergency/rescue shell still allowed |
| Firewall | UFW default deny, LAN-only SSH, SMB 445, NFS 2049, k3s ports; `DOCKER-USER` drops new non-LAN connections to published container ports | rules listed; smoke test passes with the rules active |
| ZFS | OpenZFS 2.3.9 (DKMS), ARC capped at 8 GiB, pool `data` (HDD) at `/mnt/data`, pool `apps` (SSD) at `/mnt/apps` | both pools ONLINE after reboot |
| Layout | TrueNAS-style under `/mnt`; engine internals in hidden `/mnt/apps/.engine`; `bedrock` owns only `appdata` and `stacks`; Prometheus data at `/var/lib/prometheus` (dataset `apps/engine/prometheus`) | `docs/storage-layout.md` |
| Snapshots and backup | sanoid snapshots; nightly local syncoid `apps` to `data/backups/apps` | timer enabled; first nightly run not yet observed |
| Docker | Docker CE 29.10.1 + compose plugin pinned, `zfs` storage driver on `apps/engine/docker`, metrics on `127.0.0.1:9323` | driver and root checked after reboot |
| Kubernetes | k3s v1.37.3 single node, data and kubelet on the apps pool; Helm; Argo CD app-of-apps | node Ready, Argo apps Synced and Healthy after reboot |
| Cluster add-ons | Traefik, cert-manager with local CA, OpenEBS ZFS-LocalPV (`bedrock-zfs` default), Headlamp | HTTPS to Argo CD and Headlamp; `make smoke-test` passes |
| NAS | Samba (SMB3, 445, no guest) and NFSv4 (2049, `root_squash`), LAN-only; shares `media` (rw), `backups` (ro) | exports published after reboot; no login tested |
| Monitoring | Prometheus 3.16 (15d / 20 GB), node_exporter, zfs_exporter, smartctl_exporter, dockerd and k3s/cAdvisor metrics; all on `127.0.0.1` | all host and k3s targets up; pool health, SMART status for nvme0, nvme1, sda; about 430 MB RAM |
| Reboot | `playbooks/reboot-test.yml` (opt-in) | passed at v0.16.0 in about 80 s |
| Docs | `README.md`, `TASK.md`, `CONTEXT.md`, `TROUBLESHOOTING.md`, ADRs 0001 to 0006, runbooks (create-pool, cluster-access), `docs/ui-map.md` | in repo |

## Decided, not built

- The Console: own Go web UI for datasets, shares, NAS users, snapshots, server stats, cluster status (ADR 0005). Separate repo, installed by an Ansible role
- Dockge stays for compose stacks

## Not started

- Dockge install
- The Console (read-only v0.1 first)
- Alertmanager and alert rules: placeholders only (`bedrock_alert_email`, `bedrock_smtp_*` in `group_vars`, `/etc/prometheus/rules/bedrock.yml`)
- Scraping Traefik, cert-manager, Argo CD, OpenEBS metrics
- `add-node` playbook, removal, VM test procedure
- Quality bar: kubeconform, shellcheck/shfmt, Molecule, Mermaid architecture diagram, runbooks (pool degraded, node join, k3s upgrade, snapshot restore)

## Unverified or open

- Monitoring services have not been through a reboot yet (the reboot test now covers them)
- No NAS users, so no SMB login or NFS mount tested
- `syncoid_target` unset, so no copy of the data outside the machine (biggest real risk)
- Node IP still in `TASK.md` and two runbooks (public repo); replace with a placeholder
- One unexplained anomaly: a one-shot test pod once showed host DNS (see `TROUBLESHOOTING.md`)
- `*.bedrock.avpit.net` resolves only after a wildcard record is added on the LAN resolver
- SMTP relay, NUT UPS model, Let's Encrypt DNS provider undecided
- GitHub repo is spelled `berock`; Renovate app not installed
- OS SSD `nvme1n1` is 10% worn; wear is now scraped, the alert waits for the alerting release
