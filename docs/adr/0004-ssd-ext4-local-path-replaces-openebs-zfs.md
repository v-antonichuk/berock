# Docker and Kubernetes data on a dedicated SSD (ext4, local-path); the HDD pool holds only media and backups

The original brief put PVCs on ZFS via OpenEBS ZFS-LocalPV (`data/k8s`, HDD). The operator requires all Docker and Kubernetes data on a separate SSD and the HDD pool `data` only for media and backups. `nvme0n1` (477 GB, 1% worn) becomes one ext4 filesystem labelled `bedrock-fast` at `/srv/fast` (`docker`, `k3s`, `k8s-volumes` root-owned; `appdata`, `stacks` owned by the `bedrock` service account). k3s's built-in local-path-provisioner serves PVCs from `k8s-volumes`. The parent is root-owned deliberately: an unprivileged owner of the parent could swap a daemon directory for a symlink that a root daemon would follow.

Rejected: ZFS-LocalPV on the HDD pool (violates the requirement); the OS disk's 95 GB `/home` partition (tried and dropped: smallest and 10% worn, shared failure domain with the OS); a ZFS pool on the SSD (two filesystems on one disk, ARC contention).

Consequences: no ZFS snapshots for app data; a nightly rsync mirrors it into `data/backups/fast`, which sanoid snapshots. The disk is created by the opt-in `playbooks/fast-disk-create.yml`, never by `site.yml`. `nvme0n1` held an old CasaOS install, copied to `data/backups/casaos-nvme0n1` before erasure.
