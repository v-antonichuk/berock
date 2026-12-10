# Storage layout (bedrock-01)

| Device | Size | Role | Notes |
|---|---|---|---|
| `nvme1n1` SK hynix BC501A | 119 GB | OS disk | 10% worn at 3 TB written. `/` 12G, `/var` 4G, `/tmp` 1.6G, swap 6G, `/home` 95G |
| `nvme0n1` SPCC PCIe | 477 GB | undecided | 1% worn. Holds an old install (squashfs + 465G ext4). Not touched |
| `sda` ST3000DM001 | 2.7 TB | ZFS pool `data` | Single disk, no redundancy, no replication target |

## Where things go

| Data | Location | Why |
|---|---|---|
| media, shares, backups | ZFS `data/*` | Bulk, sequential, wants snapshots and checksums |
| appdata | ZFS `data/appdata` | Owned by `bedrock`; snapshot-protected |
| Kubernetes PVCs | ZFS `data/k8s` (OpenEBS) | Placement of write-heavy volumes (Prometheus) is still open |
| Compose stacks | `/home/bedrock-data/stacks`, bind-mounted at `/opt/stacks` | Small files, SSD, no ZFS dependency to start Dockge |
| Docker images, k3s state | NOT `/var` (4 GB) | Needs a larger SSD location, decision pending |

## Rules of thumb

- Keep SSD wear low: no Prometheus, container layers or swap churn on the 10%-worn OS disk.
- Do not put system data in `/home` ad hoc; use `bedrock_fast_dir` so it stays one tunable path.
- A ZFS snapshot is not a backup. Until `syncoid_target` is set, a failed `sda` loses the pool.
- Never run `zpool create` or wipe a disk outside the opt-in playbook.
- `data/stacks` was destroyed (empty) on 09 Dec 2026 when stacks moved to the SSD.
