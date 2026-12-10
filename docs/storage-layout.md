# Storage layout (bedrock-01)

| Device | Size | Role | Notes |
|---|---|---|---|
| `nvme1n1` SK hynix BC501A | 119 GB | OS disk | 10% worn at 3 TB written. `/` 12G, `/var` 4G, `/tmp` 1.6G, swap 6G, `/home` 95G |
| `nvme0n1` SPCC PCIe | 477 GB | fast data (`/srv/fast`) | 1% worn. Was a CasaOS install; copied to `data/backups/casaos-nvme0n1`, to be erased by `playbooks/fast-disk-create.yml` (run by the operator) |
| `sda` ST3000DM001 | 2.7 TB | ZFS pool `data` | Single disk, no redundancy, no replication target |

## Where things go

| Data | Location | Why |
|---|---|---|
| media, shares, backups | ZFS `data/*` | Bulk, sequential, wants snapshots and checksums. Sanoid: shares/backups 24h/14d/6m, media 7d/3m |
| appdata (Docker volumes) | `/srv/fast/appdata` | All Docker and Kubernetes data lives on the SSD; owned by `bedrock` |
| Kubernetes PVCs | `/srv/fast/k8s-volumes` (k3s local-path) | See ADR 0004 |
| Backup of the SSD data | ZFS `data/backups/fast` | Nightly rsync (`bedrock-ssd-backup.timer`), sanoid snapshots it |
| Compose stacks | `/home/bedrock-data/stacks`, bind-mounted at `/opt/stacks` | Small files, SSD, no ZFS dependency to start Dockge |
| Docker images, k3s state, Prometheus TSDB | `/srv/fast/{docker,k3s}` | `/var` is only 4 GB and the OS SSD is 10% worn |

## Rules of thumb

- Keep SSD wear low: no Prometheus, container layers or swap churn on the 10%-worn OS disk.
- Do not put system data in `/home` ad hoc; use `bedrock_fast_dir` so it stays one tunable path.
- A ZFS snapshot is not a backup. Until `syncoid_target` is set, a failed `sda` loses the pool.
- Never run `zpool create` or wipe a disk outside the opt-in playbook.
- `data/stacks` was destroyed (empty) on 09 Dec 2026 when stacks moved to the SSD.

## Create the fast disk (once, by you)

`ansible-playbook playbooks/fast-disk-create.yml -e fast_disk=/dev/disk/by-id/<name>` prints the partitions it will erase and asks you to type the by-id name. It refuses mounted, swap or pooled disks, and ends cleanly if the `bedrock-fast` filesystem already exists. Add `--check` for plan only. The mount uses `nofail`; Docker and k3s units must require `/srv/fast` so they never write to the OS disk if it is missing.
