# Storage layout (bedrock-01)

| Device | Size | Role | Notes |
|---|---|---|---|
| `nvme1n1` SK hynix BC501A | 119 GB | OS only | 10% worn. `/` 12G, `/var` 4G, `/tmp` 1.6G, swap 6G, `/home` 95G (unused by Bedrock) |
| `nvme0n1` SPCC PCIe | 477 GB | Docker, k3s, app data | ext4 `bedrock-fast` at `/srv/fast`. 1% worn. Old CasaOS install copied to `data/backups/casaos-nvme0n1` |
| `sda` ST3000DM001 | 2.7 TB | ZFS pool `data` | Media and backups only. Single disk, no replication target |

## Where things go

| Data | Location | Owner |
|---|---|---|
| media | ZFS `data/media` (sanoid: 7d/3m) | root |
| backups | ZFS `data/backups` (sanoid: 24h/14d/6m) | root |
| Docker data root | `/srv/fast/docker` | root, 0710 |
| k3s data dir | `/srv/fast/k3s` | root |
| Kubernetes PVCs (local-path) | `/srv/fast/k8s-volumes` | root |
| appdata (container volumes) | `/srv/fast/appdata` | `bedrock` |
| Compose stacks | `/srv/fast/stacks`, bind-mounted at `/opt/stacks` | `bedrock` |
| Mirror of the SSD data | ZFS `data/backups/fast`, nightly 03:30 | root |

## Create the fast disk (once, by the operator)

`ansible-playbook playbooks/fast-disk-create.yml -e fast_disk=/dev/disk/by-id/<name>` prints the partitions it will erase and asks you to type the by-id name. It refuses mounted, swap or pooled disks, ends cleanly if `bedrock-fast` exists, and takes `--check` for plan only. Then `make apply` mounts it and creates the directories.

## Rules

- The parent `/srv/fast` stays root-owned; `bedrock` owns only leaf data dirs (ADR 0004).
- `/var` is 4 GB: never leave Docker or k3s on defaults. Their units need `RequiresMountsFor=/srv/fast` (the mount is `nofail`).
- A ZFS snapshot is not a backup. Until `syncoid_target` is set, a failed `sda` loses the pool and its snapshots.
- The rsync mirror copies live files; databases are not crash-consistent until services quiesce or dump.
