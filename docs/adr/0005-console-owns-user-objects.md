# The Console owns user objects on the Node; Ansible owns the platform

The operator wants a web UI (the Console, in Go) to manage shares and datasets instead of Cockpit. ADR 0001's model (the Console edits Git, then runs Ansible) cannot work: share and dataset values live in gitignored `host_vars` because the repo is public, so there is nothing the Console may commit. Two writers on one file would also be undone by every `make apply`.

Decision: ownership is split by object, and no file has two writers.

| Owner | Objects |
|---|---|
| Ansible | Packages, services, firewall, pools, engine datasets (`apps/engine/*`), base `smb.conf` and NFS config, the Console install and its allowed dataset parents |
| Console | Child datasets under allowed parents, SMB shares, NFS exports, NAS users, snapshot policies |

The Console keeps desired state in `/etc/bedrock/console/state.yaml` (on a snapshotted dataset) and reconciles it on change and at boot. It writes only its own files: `/etc/samba/bedrock-console.conf` (included by the Ansible `smb.conf`, validated with `testparm` before reload) and `/etc/exports.d/bedrock-console.exports`. It refuses pools, engine datasets and anything Ansible owns. Root work goes through a small privileged helper on a Unix socket with a fixed list of operations; the web process runs unprivileged. The Console lives in its own repo and is installed by an Ansible role at a pinned, checksummed version.

Rejected: the Console as sole owner like TrueNAS (Ansible would lose idempotent rebuilds of the platform); the Console committing to Git (see above); Cockpit (ADR 0001's plan, dropped by the operator).

Datasets (Console v0.2.0, bedrock v0.22.0): ZFS itself is the state, so no `state.yaml` entry is needed; the helper's policy (`console_protected`, `console_reserved`) is derived from the Ansible inventory, and `data/backups` is reserved as well as `apps/engine` because syncoid owns its children.

NAS users (Console v0.3.0, bedrock v0.23.0): the helper manages accounts with uid 3000 to 3999 (TrueNAS's range), primary group `bedrock-nas`, no shell or home; `bedrock_nas_users` is retired and the `nas` role fails if it is still set. /etc/passwd and Samba's passdb are the state.

Consequences: supersedes ADR 0001 for user objects. The `media` and `backups` shares and datasets stay in Ansible until the Console can adopt them; adoption moves them out of `bedrock_nas_shares` in one release. Rebuilding a Node needs `state.yaml` back from a snapshot or backup.
