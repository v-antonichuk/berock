# All Docker and Kubernetes data on the OS SSD /home partition (local-path), not OpenEBS ZFS-LocalPV

The original brief put PVCs on ZFS via OpenEBS ZFS-LocalPV (`data/k8s`, HDD). The operator requires all Docker and Kubernetes data on the SSD, in the `/home` partition of the OS disk (`nvme1n1p8`, 95 GB), under a root-owned `/home/bedrock-data` (`docker`, `k3s`, `k8s-volumes` root-owned; `appdata`, `stacks` owned by the `bedrock` service account). k3s's built-in local-path-provisioner serves PVCs from `k8s-volumes`. The parent is root-owned deliberately: an unprivileged owner of the parent could swap a daemon directory for a symlink that a root daemon would follow.

Rejected: ZFS-LocalPV on the HDD pool (violates the SSD requirement); a ZFS pool or a wiped `nvme0n1` as dedicated fast storage (considered, then dropped by the operator; `nvme0n1` is untouched and a copy of its old CasaOS data is in `data/backups/casaos-nvme0n1`).

Consequences: no ZFS snapshots for app data; a nightly rsync mirrors it into `data/backups/fast`, which sanoid snapshots. Data shares a disk and failure domain with the OS (10% worn at decision time) and `/home` has 89 GB: alert on `/home` usage and SSD wear, cap Docker logs and Prometheus retention.
