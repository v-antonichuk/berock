# Progress

Status at v0.16.0 (10 Dec 2026). Plan and open items: `TASK.md`. History: `CHANGELOG.md`.

## Done and verified on `bedrock-01`

| Area | What exists | Evidence |
|---|---|---|
| Approach | Ansible push from the Mac (`make check` / `make apply`), solo trunk-based, CHANGELOG + tag per push, public repo with host values in gitignored `host_vars` | second `make apply` = 0 changes; lint (yamllint, ansible-lint production) passes |
| Bootstrap | `preflight`, `bootstrap` (hostname, timezone, sudo, SSH hardening with key guard), `service_account` (`bedrock`, UID 1500, no login), `base` (packages, unattended-upgrades, smartd, NUT stub) | applied |
| Firewall | UFW default deny, LAN-only SSH, SMB 445, NFS 2049, k3s pod/service CIDRs | rules listed; ports reachable from the LAN, 111 is not |
| ZFS | OpenZFS 2.3.9 (DKMS), ARC capped at 8 GiB, pool `data` (HDD, adopted) at `/mnt/data`, pool `apps` (SSD, created by the opt-in playbook) at `/mnt/apps` | pools and datasets present |
| Layout | TrueNAS-style under `/mnt`; engine internals in hidden `/mnt/apps/.engine`; `bedrock` owns only `appdata` and `stacks` | `docs/storage-layout.md` |
| Snapshots and backup | sanoid snapshots; nightly local syncoid `apps` to `data/backups/apps` | timer enabled; first nightly run not yet observed |
| Docker | Docker CE 29.10.1 pinned, signed repo, `zfs` storage driver on `apps/engine/docker` | container runs; root and driver verified |
| Kubernetes | k3s v1.37.3 single node, data and kubelet on the apps pool; Helm; Argo CD app-of-apps | node Ready, six Argo apps Synced and Healthy |
| Cluster add-ons | Traefik, cert-manager with local CA, OpenEBS ZFS-LocalPV (`bedrock-zfs` default), Headlamp | HTTPS to Argo CD and Headlamp |
| Cluster test | `make smoke-test`: Ingress reachable, PVC is a ZFS dataset, cleanup removes it | passes on repeated runs |
| Docker + k3s networking | FORWARD policy DROP, yet pod DNS, Service-by-name and egress work | checked in pods |
| NAS | Samba (SMB3, 445 only, no guest) and NFSv4 (2049, `root_squash`), LAN-only; shares `media` (rw), `backups` (ro); group `bedrock-nas` | listening and exports checked; no login tested |
| Security | kubeconfig `0600` (security review), SSH key-guarded hardening, root password locked, container ports LAN-only (`DOCKER-USER`), no secrets in Git | `passwd -S root` = L; rules listed; smoke test passes |
| Reboot | `playbooks/reboot-test.yml` | passes: everything back in about 80 s |
| Docs | `README.md`, `TASK.md`, `CONTEXT.md`, `TROUBLESHOOTING.md`, ADRs 0001 to 0006, runbooks (create-pool, cluster-access), `docs/ui-map.md` | in repo |

## Not started

- Dockge
- The Console (Go web UI, own repo; ADR 0005)
- Host Prometheus + Alertmanager, exporters (node, ZFS, smartctl, dockerd), kube-state-metrics, alert rules (ADR 0006)
- `add-node` playbook, removal, VM test procedure
- Quality bar: kubeconform, shellcheck/shfmt, Molecule, Mermaid architecture diagram, runbooks (pool degraded, node join, k3s upgrade, snapshot restore)

## Unverified or open

- No NAS users, so no SMB login or NFS mount tested
- `syncoid_target` unset, so no copy of the data outside the machine
- CI results not checked; shellcheck and kubeconform not run
- One unexplained anomaly: a one-shot test pod once showed host DNS (see `TROUBLESHOOTING.md`)
- `*.bedrock.avpit.net` resolves only after a wildcard record is added on the LAN resolver
- SMTP relay, NUT UPS model, Let's Encrypt DNS provider undecided
- GitHub repo is spelled `berock`
- OS SSD `nvme1n1` is 10% worn; wear alerts pending monitoring
- Renovate app not installed
