# Storage layout (bedrock-01)

| Device | Size | Role | Notes |
|---|---|---|---|
| `nvme1n1` SK hynix BC501A | 119 GB | OS disk and container data | 10% worn at 3 TB written. `/` 12G, `/var` 4G, `/tmp` 1.6G, swap 6G, `/home` 95G |
| `nvme0n1` SPCC PCIe | 477 GB | unused | 1% worn. Old CasaOS install, untouched; copy in `data/backups/casaos-nvme0n1` |
| `sda` ST3000DM001 | 2.7 TB | ZFS pool `data` | Single disk, no redundancy, no replication target |

## Where things go

| Data | Location | Owner |
|---|---|---|
| media, shares, backups | ZFS `data/*` | root. Sanoid: shares/backups 24h/14d/6m, media 7d/3m |
| Docker data root | `/home/bedrock-data/docker` | root, 0710 |
| k3s data dir | `/home/bedrock-data/k3s` | root |
| Kubernetes PVCs (local-path) | `/home/bedrock-data/k8s-volumes` | root |
| appdata (container volumes) | `/home/bedrock-data/appdata` | `bedrock` |
| Compose stacks | `/home/bedrock-data/stacks`, bind-mounted at `/opt/stacks` | `bedrock` |
| Mirror of the above | ZFS `data/backups/fast`, nightly 03:30 | root |

## Rules

- The parent `/home/bedrock-data` stays root-owned; `bedrock` owns only leaf data dirs (ADR 0004).
- `/var` is 4 GB: never leave Docker or k3s on defaults. Docker and k3s units need `RequiresMountsFor=/home`.
- `/home` has 89 GB and shares a disk with the OS: alert at 80% usage and on SSD wear; cap Docker log size and Prometheus retention.
- A ZFS snapshot is not a backup. Until `syncoid_target` is set, a failed `sda` loses the pool and its snapshots.
- The rsync mirror copies live files; databases are not crash-consistent until services quiesce or dump.
