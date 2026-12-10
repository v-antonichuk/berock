# Create the ZFS pools

Pool `apps` (SSD): see `docs/storage-layout.md`, `playbooks/apps-pool-create.yml`. Pool `data` (HDD) below.


`site.yml` never creates a pool. This is the only play that runs `zpool create`.

1. Find the disk: `ssh avp@192.168.0.190 'ls -l /dev/disk/by-id | grep -v -E "part|nvme"'`
2. Preview (prints the checks and the exact command, changes nothing):
   `.venv/bin/ansible-playbook playbooks/zfs-create-pool.yml --check -e confirm_pool_name=x -e '{"pool_disks":["/dev/disk/by-id/ata-..."]}'`
3. Create (prompts for the pool name):
   `.venv/bin/ansible-playbook playbooks/zfs-create-pool.yml -e '{"pool_disks":["/dev/disk/by-id/ata-..."]}'`
4. `make apply` now creates the datasets and sets ownership.

Refused automatically: non-by-id paths, disks with partitions, signatures or a ZFS label, a pool that already exists (play ends cleanly).
Mirror: add `-e pool_layout=mirror` with two disks. Adding a mirror pair to an existing pool needs its own playbook (not written yet).

## The disk already holds a pool

`zpool import` (no arguments) lists pools found on attached disks without importing them. If it shows the pool you want, do NOT run the create playbook: it refuses non-blank disks on purpose. Import instead (see the import runbook once written) and review existing datasets before `make apply` creates or re-mounts any.

## Importing an existing pool (done on bedrock-01, 09 Dec 2026)

`sda` held a former TrueNAS pool `data` (only `.system` and an empty `avp` dataset). Adopted with:
`sudo zpool import -f -N data` (`-N` = no mounts, inspect first), then `make apply`, which mounts the root and creates the datasets.
`data/.system` is leftover TrueNAS state and can be removed once you are sure: `sudo zfs destroy -r data/.system`.
