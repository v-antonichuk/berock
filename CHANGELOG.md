# Changelog

## [v0.26.1] - 11 Dec 2026

### Fixed
- Console v0.6.2: Unraid apps with PUID/PGID (linuxserver, hotio) start; they get the baseline capabilities to drop to 568 and the media group

## [v0.26.0] - 11 Dec 2026

### Added
- Console v0.6.1: Unraid Community Applications as a second app store catalog (about 3,200 installable templates); runbook section on Unraid templates

## [v0.25.0] - 11 Dec 2026

### Added
- Console v0.5.0: app store (Apps → Discover) with TrueNAS catalog apps, screenshots, install and configure forms, ten tested recipes; ADR 0011
- `console` role passes `apps_domain`, `nfs_server`, `media_export`, `media_gid`, `timezone` and `app_template_version` to the Console
- `bedrock_versions.app_template_chart` pins bjw-s app-template 5.4.0

## [v0.24.2] - 11 Dec 2026

### Changed
- Ansible collections pinned in `requirements.yml` (ansible.posix 2.2.2, community.general 14.1.0); Python tooling pinned exactly in `requirements.txt`; Renovate groups both as "ansible tooling"
- CI actions pinned to commit SHAs; `make syntax` checks every playbook, not only `site.yml`
- `ansible.cfg`: `inject_facts_as_vars = False` (facts only via `ansible_facts`), unparseable inventory fails the run
- `docker` role validates `daemon.json` with `dockerd --validate` before writing it
- `bootstrap` role reads `authorized_keys` from the admin's real home directory (getent), not `/home/<user>`
- `zfs_datasets` role declares its inputs in `meta/argument_specs.yml` (checked when the role starts)
- `ansible.builtin.systemd` replaced by `ansible.builtin.systemd_service` everywhere

## [v0.24.1] - 10 Dec 2026

### Security
- Admission policy `bedrock-app-hostnames`: in `app-<name>` namespaces Ingress and Certificate hosts must be exactly `<name>.bedrock.<domain>` (no catch-all, platform names reserved); Traefik and Gateway API routes refused; CertificateRequests only from cert-manager. Stops a chart from taking over Argo CD, Portainer or Console hostnames or getting a trusted `bedrock-ca` certificate for them
- AppProject `catalog` also blacklists `traefik.io` and `gateway.networking.k8s.io` kinds

## [v0.24.0] - 10 Dec 2026

### Added
- Console v0.4.1: Apps page deploys charts from public Helm and OCI repositories as Argo CD Applications (ADR 0010)
- Argo CD watches namespace `bedrock-catalog`; AppProject `catalog` (any public source, `app-*` destinations only)
- Admission policies: Pod Security baseline forced on `app-*` namespaces; LoadBalancer and NodePort services refused there
- `console` role: namespace `bedrock-catalog`, Role for Applications and ConfigMap `catalog-repos`, repository list seeded once (bjw-s, TrueCharts)

## [v0.23.0] - 10 Dec 2026

### Added
- Console v0.3.0: NAS users (Samba logins) on the Users page; helper policy `user_group`, uids `bedrock_nas_uid_min` 3000 to `bedrock_nas_uid_max` 3999

### Removed
- `bedrock_nas_users` and the `nas` role's user task; the role fails if the variable is still set

## [v0.22.0] - 10 Dec 2026

### Added
- Console v0.2.0: create, edit and delete datasets from the Storage page
- `bedrock-console-helper` (root, Unix socket, accepts only the `console` user) with policy `/etc/bedrock-console/helper.json`: pools, Ansible-owned datasets, reserved `apps/engine` and `data/backups`, permission presets
- Reboot test checks `bedrock-console-helper`

### Changed
- sanoid snapshots children of `data/media` (`recursive = yes`)

## [v0.21.0] - 10 Dec 2026

### Added
- `portainer_agent` role: Portainer agent 2.45.5 (digest-pinned) for the host Docker engine, host network on 9001, reachable from pods only
- `AGENT_SECRET` generated on the Node, shared with Portainer through Secret `portainer-agent-secret`
- Reboot test checks the `portainer-agent` container
- Runbook: Portainer setup token, Docker environment

### Removed
- In-cluster Portainer agent applied from the Portainer wizard (namespace `portainer`): LoadBalancer exposed cluster-admin on LAN 9001 and captured the host agent's port

## [v0.20.1] - 10 Dec 2026

### Fixed
- Portainer crash loop: `--trusted-origins` needs a full URL (`https://…`), not a bare host

## [v0.20.0] - 10 Dec 2026

### Added
- Argo CD app `portainer`: Portainer Business Edition 2.45.5 (chart 245.5.0) at `portainer.bedrock.<domain>`, `bedrock-ca` TLS, ClusterIP only, data on `bedrock-zfs-retain`
- ADR 0009; Portainer in `docs/ui-map.md` and `docs/runbooks/cluster-access.md`

## [v0.19.2] - 10 Dec 2026

### Changed
- `user-apps` sets `recurse: false` explicitly, matching the files `tests/check-user-apps.py` checks
- PROGRESS: app catalog verification recorded

## [v0.19.1] - 10 Dec 2026

### Security
- Parent app `user-apps` moved to AppProject `user-apps` (Argo CD Applications only, no cluster objects)
- `tests/check-user-apps.py` in `make lint` and CI: user Applications must use project `apps` and namespace `bedrock-apps` or `app-*`

## [v0.19.0] - 10 Dec 2026

### Added
- Argo CD repositories TrueCharts (`oci.trueforge.org/truecharts`) and bjw-s (`ghcr.io/bjw-s-labs/helm`), declarative in `k8s/platform/repositories.yaml`
- AppProject `apps`: registered sources only, namespaces `bedrock-apps` and `app-*`, Namespace as the only cluster object
- App `user-apps` syncing `k8s/apps/user/`; template in its README
- StorageClass `bedrock-zfs-retain` for app data
- ADR 0008; Headlamp token command in `docs/runbooks/cluster-access.md`

### Fixed
- CHANGELOG headings for v0.17.0 and v0.18.0 restored

## [v0.18.1] - 10 Dec 2026

### Fixed
- Console v0.1.1: browser logins were refused as "cross-origin request refused" (`Origin: null` under `Referrer-Policy: no-referrer`)

## [v0.18.0] - 10 Dec 2026

### Added
- `console` role: Bedrock Console v0.1.0 (read-only web UI, pinned and checksummed), `console` user, systemd sandbox, HTTPS on `:8443` LAN-only
- Console certificate from `bedrock-ca` (IP SAN templated, not in Git) and read-only `bedrock-console` ServiceAccount
- Admin password generated on the Node into `/root/.bedrock-secrets/console-admin`
- ADR 0007, `docs/runbooks/console.md`; reboot test checks `bedrock-console`

### Fixed
- `backups` share comment was cut at the comma (unquoted in a YAML flow mapping)

### Changed
- Node IP and admin user replaced with placeholders in `TASK.md` and runbooks

## [v0.17.0] - 10 Dec 2026

### Added
- `monitoring` role: Prometheus 3.16.0, node_exporter 1.13.1, zfs_exporter 2.5.2, smartctl_exporter 0.15.0 (pinned, checksummed, systemd, `127.0.0.1` only)
- Dataset `apps/engine/prometheus` at `/var/lib/prometheus`; 15d / 20 GB retention
- Docker metrics on `127.0.0.1:9323`
- Read-only `host-prometheus` ServiceAccount; k3s and cAdvisor scraped from the host
- Argo CD app `kube-state-metrics` (chart 9.2.0)
- Alerting placeholders: `bedrock_smtp_host`, `bedrock_smtp_from`, `bedrock_smtp_user`, empty rules file
- Reboot test covers the monitoring services and dataset

### Changed
- `PROGRESS.md` rewritten for v0.17.0

## [v0.16.0] - 10 Dec 2026

### Added
- `bootstrap`: root password locked (`bedrock_root_lock`); emergency/rescue mode still open a console shell
- `firewall`: `DOCKER-USER` rules drop new non-LAN connections to published container ports (`bedrock_firewall_docker_user`)
- `playbooks/reboot-test.yml`: opt-in reboot with checks for pools, mounts, services, Docker, node Ready, Argo CD apps
- ADR 0005 (Console owns user objects, Ansible owns the platform), ADR 0006 (Prometheus on the host)
- `PROGRESS.md`

### Verified
- Reboot test passes on `bedrock-01`; second apply 0 changes; smoke test passes with `DOCKER-USER` active

### Changed
- Cockpit and kube-prometheus-stack dropped from the plan; ADRs 0001 and 0002 amended

## [v0.15.0] - 10 Dec 2026

### Added
- `nas` role: Samba (SMB3, port 445 only, no guest, no NetBIOS) and NFSv4 (TCP 2049, `root_squash`), both LAN-only in UFW
- `bedrock_nas_users`, `bedrock_nas_shares`, group `bedrock-nas` (GID 1600); shares `media` (rw) and `backups` (ro)

### Changed
- `media` dataset is `root:bedrock-nas` mode `2775`
- `zfs_datasets` ownership task tolerates a group created in the same run during check mode

## [v0.14.0] - 09 Dec 2026

### Added
- One-time bootstrap sync for the manual-sync Argo CD apps (`argocd` role)
- `docs/runbooks/cluster-access.md`, `docs/ui-map.md`; troubleshooting entries

### Changed
- k3s kubeconfig mode `0600` (was `0644` from the original brief; found by security review)
- Smoke test retries the first request while Traefik learns the Service

## [v0.13.0] - 09 Dec 2026

### Added
- `helm`, `k3s`, `argocd` roles (pinned, checksum-verified; k3s data and kubelet on the apps pool, Traefik and local-storage disabled)
- `k8s/`: Argo CD app-of-apps, Applications (Traefik, cert-manager, OpenEBS ZFS-LocalPV, Headlamp, platform), values, CA ClusterIssuer, StorageClass `bedrock-zfs`
- `make smoke-test` (`tests/smoke-test.sh`, `k8s/smoke/test.yaml`)

## [v0.12.1] - 09 Dec 2026

### Added
- `TASK.md`: brief revised to current decisions, with a status checklist

## [v0.12.0] - 09 Dec 2026

### Added
- ZFS pool `apps` on `nvme0n1` with datasets for engine (docker, k3s, k8s-volumes), appdata, stacks; `playbooks/apps-pool-create.yml` (opt-in wipe + create)
- `apps_backup` role: nightly local syncoid from `apps` to `data/backups/apps`
- `zfs_datasets` role is reusable per pool; sanoid covers `apps` datasets once the pool exists

### Changed
- Docker uses the `zfs` storage driver on `apps/engine/docker`; guard requires the dataset mounted
- ADR 0004 replaced (`0004-apps-zfs-pool-on-ssd.md`); OpenEBS ZFS-LocalPV is back for PVCs

### Removed
- ext4 `apps_storage` role, `apps-disk-create.yml`, rsync `ssd_backup` role

## [v0.11.0] - 09 Dec 2026

### Changed
- TrueNAS-style layout: apps SSD at `/mnt/apps` (hidden root-only `.engine/` for docker, k3s, k8s-volumes; `appdata/`, `stacks/` for `bedrock`), pool at `/mnt/data`
- Renamed `fast_storage` role to `apps_storage`, `fast-disk-create.yml` to `apps-disk-create.yml`, filesystem label to `bedrock-apps`
- Nightly mirror now lands in `/mnt/data/backups/apps`
- ADR 0004 and storage docs rewritten

## [v0.10.0] - 09 Dec 2026

### Added
- `docker` role: Docker CE 29.10.1 from the signed Docker apt repo (key fingerprint pinned), data root on the fast SSD, containerd image store disabled so layers stay in the data root, log rotation, `RequiresMountsFor`; skipped with a warning until the fast disk exists
- Pinned Docker versions in `versions.yml`

## [v0.9.0] - 09 Dec 2026

### Changed
- Docker, k3s and app data go on a dedicated SSD (`nvme0n1`, ext4 `bedrock-fast` at `/srv/fast`); the `/home` layout from v0.8.0 is dropped
- ZFS pool holds only `media` and `backups`; `shares` dataset removed (and from sanoid)
- ADR 0004 and storage docs rewritten

### Added
- `playbooks/fast-disk-create.yml` restored (opt-in, typed confirmation, refuses mounted disks)

## [v0.8.0] - 09 Dec 2026

### Changed
- Container data lives under `/home/bedrock-data` on the OS SSD (docker, k3s, k8s-volumes, appdata, stacks); ADR 0004 rewritten
- `ssd_backup` timer now enabled once the data directory exists

### Removed
- `playbooks/fast-disk-create.yml` and the `/srv/fast` mount (nvme0n1 stays untouched)

## [v0.7.0] - 09 Dec 2026

### Added
- `sanoid` role: snapshot policy for media, shares, backups; warns while `bedrock_syncoid_target` is unset
- `ssd_backup` role: nightly rsync of SSD data to `data/backups/fast` (timer enabled only once the SSD exists)
- ADR 0004

### Changed
- `appdata` and `k8s` datasets removed from ZFS; SSD directories `appdata`, `k8s-volumes`, `docker`, `k3s`
- OpenEBS ZFS-LocalPV dropped in favour of k3s local-path

## [v0.6.1] - 09 Dec 2026

### Fixed
- storage-layout wording: fast disk not yet erased

## [v0.6.0] - 09 Dec 2026

### Added
- `playbooks/fast-disk-create.yml`: opt-in wipe of a by-id disk into an ext4 `bedrock-fast` filesystem at `/srv/fast`
- `fast_storage` mounts it on later runs and warns loudly while it does not exist
- `parted` in base packages

## [v0.5.0] - 09 Dec 2026

### Added
- `fast_storage` role: SSD-backed `/home/bedrock-data/stacks` bind-mounted at `/opt/stacks`
- `docs/storage-layout.md`

### Changed
- Stacks moved off ZFS (`data/stacks` removed from `bedrock_zfs_datasets`)

## [v0.4.2] - 09 Dec 2026

### Fixed
- `zfs_datasets` mounts the pool root before creating children

### Changed
- Adopted the existing pool `data` on sda (runbook updated)

## [v0.4.1] - 09 Dec 2026

### Fixed
- README status line typos

## [v0.4.0] - 09 Dec 2026

### Added
- `zfs` role: contrib repo, OpenZFS 2.3 via DKMS, `zfs_arc_max` 8 GiB
- `zfs_datasets` role (warns and skips when the pool is absent)
- `playbooks/zfs-create-pool.yml`: opt-in, by-id disks, blank-disk checks, typed confirmation
- Runbook `docs/runbooks/create-pool.md`

## [v0.3.0] - 09 Dec 2026

### Added
- `base` role: packages, unattended-upgrades (no auto-reboot), smartd (daily short, weekly long test), NUT stub
- `firewall` role: UFW default-deny, LAN-only `bedrock_firewall_lan_tcp` (SSH for now)

### Changed
- README status updated; first-run `su` limitation documented

## [v0.2.0] - 09 Dec 2026

### Added
- `service_account` role: no-login `bedrock` user, UID/GID 1500, owner of application data
- `make first-run` (escalates with `su` until sudo is installed)

## [v0.1.0] - 09 Dec 2026

### Added
- Ansible project skeleton: inventory, `site.yml`, `preflight` and `bootstrap` roles
- Lint tooling (yamllint, ansible-lint), Makefile, CI workflow, Renovate config
- ADRs 0001-0003, `CONTEXT.md` glossary
