# Bedrock

Ansible project that configures a Debian 13 homelab Node as a NAS (ZFS, Samba, NFS), a Docker host and a single-node k3s cluster with monitoring. Run from your own machine (the Control node); Nodes are never configured by hand. See [CONTEXT.md](CONTEXT.md) for terms and [docs/adr](docs/adr) for decisions.

## Status

v0.26.0: `preflight`, `bootstrap` (hostname, timezone, sudo, SSH hardening, root locked), `service_account`, `base` (packages, unattended-upgrades, smartd, NUT stub), `firewall` (UFW, container ports LAN-only), `zfs`, `zfs_datasets`, `nas` (Samba, NFSv4), `sanoid`, `apps_backup`, `docker`, `helm`, `k3s`, `argocd`, `monitoring` (Prometheus on the host), `console` (web UI; datasets and NAS users change through a root helper, apps deploy as Argo CD Applications, [bedrock-console](https://github.com/v-antonichuk/bedrock-console)) and `portainer_agent` (host Docker in Portainer) (single-node cluster with Traefik, cert-manager, OpenEBS ZFS-LocalPV and Headlamp via Argo CD). See `TASK.md` for status and `docs/runbooks/cluster-access.md`. Console: `https://<node-ip>:8443`, see `docs/runbooks/console.md`. User apps: Console → Apps → Discover (TrueNAS and Unraid catalog apps with install forms, ADR 0011) or any public Helm or OCI chart (ADR 0010), Portainer Business Edition at `https://portainer.bedrock.<domain>` (ADR 0009), or Git via Argo CD project `apps`, see `k8s/apps/user/README.md`. Dockge, alerting, and Console shares and snapshot policies land in later releases. Prometheus UI: `ssh -L 9090:127.0.0.1:9090 <admin>@<node-ip>`. Reboot test: `ansible-playbook playbooks/reboot-test.yml -e confirm=reboot`. NAS logins: Console → Users (uids 3000 to 3999, group `bedrock-nas`).

## Quick start

1. Install Debian 13 minimal on the OS disk. Create an admin user, tick "SSH server", leave the pool disks alone.
2. Reserve the Node's address in your router, then from your machine run `ssh-copy-id <admin>@<node-ip>`.
3. `make setup`
4. `cp inventory/host_vars/bedrock-01.yml.example inventory/host_vars/bedrock-01.yml` and fill in the values. This file is gitignored because the repo is public.
5. `make ping`, then `make check` (dry run with diff), then `make apply`.

A second `make apply` must report no changes.
