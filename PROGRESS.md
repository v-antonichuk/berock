# Progress

Status at v0.26.0 (11 Dec 2026). Plan and open items: `TASK.md`. History: `CHANGELOG.md`. Decisions: `docs/adr/`.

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
| App catalogs | Argo CD repositories TrueCharts and bjw-s, AppProject `apps`, app `user-apps` (`k8s/apps/user/`), StorageClass `bedrock-zfs-retain` (ADR 0008) | TrueCharts jellyfin 26.1.0 and bjw-s app-template 5.4.0 render in project `apps`; destination `kube-system` refused; `user-apps` Synced/Healthy |
| Portainer | Business Edition 2.45.5 via Argo CD, `portainer.bedrock.<domain>`, data on `bedrock-zfs-retain`; host Docker through `portainer_agent` (ADR 0009) | license applied; agent reachable from pods (`/ping` 204), not from the LAN; second apply 0 changes |
| NAS | Samba (SMB3, 445, no guest) and NFSv4 (2049, `root_squash`), LAN-only; shares `media` (rw), `backups` (ro) | exports published after reboot; no login tested |
| Monitoring | Prometheus 3.16 (15d / 20 GB), node_exporter, zfs_exporter, smartctl_exporter, dockerd and k3s/cAdvisor metrics; all on `127.0.0.1` | all host and k3s targets up; pool health, SMART status for nvme0, nvme1, sda; about 430 MB RAM |
| Console | Bedrock Console v0.6.1 (own repo `bedrock-console`, Go): overview (host stats, 24 h charts, pools, scrub age, SMART, Docker, cluster), storage with dataset create/edit/delete, NAS users, Apps (public charts as Argo CD Applications, ADR 0010; app store from the TrueNAS and Unraid catalogs, ADR 0011), shares, cluster pages; HTTPS `:8443` LAN-only with a Bedrock CA cert; one admin, argon2id, CSRF, lockout; root helper on a Unix socket for changes | helper answers only the `console` uid (root refused, others denied by socket mode); web and helper tests drive create/edit/delete through a real socket; live create/delete on the Node not yet run (needs the operator) |
| Reboot | `playbooks/reboot-test.yml` (opt-in) | passed at v0.17.0 including monitoring; Console added since, not yet rebooted |
| Docs | `README.md`, `TASK.md`, `CONTEXT.md`, `TROUBLESHOOTING.md`, ADRs 0001 to 0011, runbooks (create-pool, cluster-access, console), `docs/ui-map.md` | in repo |

## Decided, not built

- Console write features: privileged helper, datasets, shares, NAS users, snapshot policies (ADR 0005)
- Dockge stays for compose stacks

## Not started

- Dockge install
- Console writes (privileged helper first)
- Alertmanager and alert rules: placeholders only (`bedrock_alert_email`, `bedrock_smtp_*` in `group_vars`, `/etc/prometheus/rules/bedrock.yml`)
- Scraping Traefik, cert-manager, Argo CD, OpenEBS metrics
- `add-node` playbook, removal, VM test procedure
- Quality bar: kubeconform, shellcheck/shfmt, Molecule, Mermaid architecture diagram, runbooks (pool degraded, node join, k3s upgrade, snapshot restore)

## Unverified or open

- Console has not been through a reboot yet (the reboot test covers it)
- First ZFS scrub of both pools: Debian cron, Sunday 13 Dec 2026 (second Sunday); `apps` never scrubbed so far
- `data` pool carries TrueNAS leftovers (`data/.system/*`, about 2.4 GB) and an unmanaged user dataset; decide whether to keep
- No NAS users, so no SMB login or NFS mount tested
- `syncoid_target` unset, so no copy of the data outside the machine (biggest real risk)
- Node IP was in `TASK.md` and runbooks before v0.18.0 (now placeholders); it stays in Git history
- One unexplained anomaly: a one-shot test pod once showed host DNS (see `TROUBLESHOOTING.md`)
- `*.bedrock.avpit.net` resolves only after a wildcard record is added on the LAN resolver
- SMTP relay, NUT UPS model, Let's Encrypt DNS provider undecided
- GitHub repo is spelled `berock`; Renovate app not installed
- OS SSD `nvme1n1` is 10% worn; wear is now scraped, the alert waits for the alerting release
