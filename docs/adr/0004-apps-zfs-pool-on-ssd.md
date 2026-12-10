# Docker and Kubernetes data in a dedicated ZFS pool `apps` on the SSD; the HDD pool holds only media and backups

The operator requires all Docker, Prometheus and cluster data on a separate SSD, as ZFS datasets, and the HDD pool `data` only for media and backups. `nvme0n1` becomes the single-disk pool `apps` (ashift 12, zstd, autotrim) mounted at `/mnt/apps`, laid out like TrueNAS: engine internals hidden under `/mnt/apps/.engine` (`engine/docker`, `engine/k3s`, `engine/k8s-volumes`), user data in `appdata` and `stacks` (owned by the `bedrock` service account). This restores OpenEBS ZFS-LocalPV from the original brief: PVCs (Prometheus, Grafana) become datasets under `apps/engine/k8s-volumes`.

Docker uses its official `zfs` storage driver (`zfs.fsname=apps/engine/docker`) because `overlay2` is not supported on ZFS. k3s's containerd needs a ZFS snapshotter dataset at its snapshotter path; that is handled in the k3s role. Parents are root-owned: an unprivileged owner of a parent could swap a daemon directory for a symlink that a root daemon would follow.

Rejected (each tried or considered, then dropped): ext4 on the SSD with local-path (lacks ZFS snapshots and ZFS-LocalPV), the OS disk's `/home`, `/srv/fast`, ZFS-LocalPV on the HDD pool.

Consequences: Docker layers become many small datasets; they are not snapshotted or backed up (rebuildable). `appdata`, `stacks` and the k8s volumes are snapshotted by sanoid and replicated nightly by local syncoid into `data/backups/apps`. The pool is created only by the opt-in `playbooks/apps-pool-create.yml`. `nvme0n1` held an old CasaOS install, copied to `/mnt/data/backups/casaos-nvme0n1` before erasure.
