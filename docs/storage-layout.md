# Storage layout (bedrock-01)

TrueNAS-style: everything mounts under `/mnt`; engine internals are hidden and separate from user data.

| Device | Size | Role | Notes |
|---|---|---|---|
| `nvme1n1` SK hynix BC501A | 119 GB | OS only | 10% worn. `/` 12G, `/var` 4G, `/tmp` 1.6G, swap 6G, `/home` 95G (unused by Bedrock) |
| `nvme0n1` SPCC PCIe | 477 GB | Apps disk, `/mnt/apps` | ext4 label `bedrock-apps`. Old CasaOS install copied to `/mnt/data/backups/casaos-nvme0n1` |
| `sda` ST3000DM001 | 2.7 TB | ZFS pool `data`, `/mnt/data` | Media and backups only. Single disk, no replication target |

## Tree

```
/mnt/data                  HDD ZFS pool
  media/                   sanoid 7d/3m
  backups/                 sanoid 24h/14d/6m   (apps/ = nightly mirror of the apps disk)
/mnt/apps                  SSD ext4, root-owned
  .engine/                 root 0700, internal, never shared
    docker/  k3s/  k8s-volumes/
  appdata/                 owner bedrock (container volumes)
  stacks/                  owner bedrock, bind-mounted at /opt/stacks
```

## Create the apps disk (once, by the operator)

`ansible-playbook playbooks/apps-disk-create.yml -e apps_disk=/dev/disk/by-id/<name>` prints the partitions it will erase and asks you to type the by-id name. It refuses mounted, swap or pooled disks, ends cleanly if `bedrock-apps` exists, and takes `--check` for plan only. Then `make apply` mounts it and creates the tree.

## Rules

- `/mnt/apps` and `.engine` stay root-owned; `bedrock` owns only `appdata` and `stacks` (ADR 0004).
- `/var` is 4 GB: never leave Docker or k3s on defaults. Their units need `RequiresMountsFor=/mnt/apps` (the mount is `nofail`).
- A ZFS snapshot is not a backup. Until `syncoid_target` is set, a failed `sda` loses the pool and its snapshots.
- The rsync mirror copies live files; databases are not crash-consistent until services quiesce or dump.
- Never share `.engine` over SMB or NFS (same advice as TrueNAS for its `ix-apps`).
