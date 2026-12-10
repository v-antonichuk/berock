# Storage layout (bedrock-01)

TrueNAS-style: everything mounts under `/mnt`; engine internals are hidden and separate from user data.

| Device | Size | Role | Notes |
|---|---|---|---|
| `nvme1n1` SK hynix BC501A | 119 GB | OS only | 10% worn. `/` 12G, `/var` 4G, `/tmp` 1.6G, swap 6G, `/home` 95G (unused by Bedrock) |
| `nvme0n1` SPCC PCIe | 477 GB | ZFS pool `apps`, `/mnt/apps` | Docker, k3s, k8s volumes, app data. Old CasaOS install copied to `/mnt/data/backups/casaos-nvme0n1` |
| `sda` ST3000DM001 | 2.7 TB | ZFS pool `data`, `/mnt/data` | Media and backups only. Single disk, no remote replication target |

## Datasets

| Dataset | Mountpoint | Owner | Snapshots |
|---|---|---|---|
| `apps/engine` | `/mnt/apps/.engine` (0700) | root | no |
| `apps/engine/docker` | `.engine/docker` | root | no (rebuildable; Docker `zfs` driver parent) |
| `apps/engine/k3s` | `.engine/k3s` | root | no |
| `apps/engine/k8s-volumes` | `.engine/k8s-volumes` | root | sanoid, recursive (Prometheus, Grafana PVCs) |
| `apps/appdata` | `/mnt/apps/appdata` | `bedrock` | sanoid |
| `apps/stacks` | `/opt/stacks` | `bedrock` | sanoid |
| `data/media` | `/mnt/data/media` | root | sanoid 7d/3m |
| `data/backups` | `/mnt/data/backups` | root | sanoid 24h/14d/6m |
| `data/backups/apps/*` | `/mnt/data/backups/apps` | root | nightly local `syncoid` from `apps/{appdata,stacks,engine/k8s-volumes}` |

## Create the apps pool (once, by the operator)

`ansible-playbook playbooks/apps-pool-create.yml -e apps_disk=/dev/disk/by-id/<name>` prints the partitions it will erase and asks you to type the by-id name. It refuses mounted, swap or pooled disks, ends cleanly if pool `apps` exists, and takes `--check` for plan only. Then `make apply` creates the datasets, installs Docker and enables the replication timer.

## Rules

- `/mnt/apps/.engine` stays root-only; never share it over SMB or NFS (same advice as TrueNAS for `ix-apps`).
- `/var` is 4 GB: never leave Docker or k3s on defaults. Docker units require its dataset mounted before start.
- Docker runs on the `zfs` storage driver, never `overlay2`, on this pool.
- A ZFS snapshot is not a backup. Both pools are single disks; until `syncoid_target` is set, a failed `sda` loses the HDD pool, its snapshots and the replicated copy of app data.
