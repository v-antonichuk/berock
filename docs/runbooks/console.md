# Console access

1. Trust the Bedrock CA once (see `cluster-access.md`, "Trust the local CA"). The Console certificate is signed by it.
2. Open `https://<node-ip>:8443`, or `https://console.bedrock.<domain>:8443` once the wildcard DNS record exists.
3. Log in as `admin` with the password from the Node:

```
ssh <admin>@<node-ip> 'sudo cat /root/.bedrock-secrets/console-admin'
```

Rotate the password: on the Node, `sudo rm /root/.bedrock-secrets/console-admin /etc/bedrock-console/admin.hash`, then `make apply` and `sudo systemctl restart bedrock-console`.

Logs: `journalctl -u bedrock-console` (logins, failures, and every change with user and client address). Lockout: 5 failures from one address block it for 15 minutes; a restart clears it.

## Datasets (v0.2)

*Storage → New dataset*, or *Add child*, *Edit*, *Delete* on a row. Changes run through `bedrock-console-helper` (root, `/run/bedrock-console/helper.sock`, policy `/etc/bedrock-console/helper.json`); `journalctl -u bedrock-console-helper` logs each operation.

| Rule | Where it comes from |
|---|---|
| Datasets live in pools `data` and `apps` | `bedrock_zfs_pool`, `bedrock_apps_pool` |
| Ansible's datasets (`bedrock_zfs_datasets`, `bedrock_apps_datasets`) show "managed": no edit or delete, children allowed | `console_protected` |
| `apps/engine` and `data/backups` (engine internals, syncoid replicas): nothing at all | `console_reserved` |
| Permission presets: `share` (root:`bedrock-nas` 2775), `private` (root:root 0750), `appdata` (`bedrock` 0755) | `roles/console/templates/helper.json.j2` |
| Delete: no children, not under an SMB/NFS share, name typed, snapshot count confirmed | helper |

## NAS users (v0.3)

*Users → New user*: name, optional full name, optional uid, Samba password (12+ characters). The account has no shell and no home; its primary group is `bedrock-nas`, which every share allows. The helper manages only uids 3000 to 3999 (`bedrock_nas_uid_min`/`max`), never the admin or service accounts. Set uid 3000 to own files left by a TrueNAS user again (e.g. `data/avp`). Passwords go to `smbpasswd` on stdin and are redacted in `journalctl -u bedrock-console-helper`. Accounts live in `/etc/passwd` and Samba's `passdb.tdb` on the root disk, not on a snapshotted dataset: after a reinstall, create them again with the same uids.

## Apps (v0.4)

*Apps* lists the apps deployed from the Console and the chart repositories (seeded with bjw-s and TrueCharts).

1. *Browse* a repository. HTTPS Helm repositories are searchable; OCI registries (`oci://…`) cannot list charts, so type the chart name (TrueCharts: see truecharts.org; bjw-s: `app-template`).
2. Pick the version, read the default values, write only the values you change, name the app, *Deploy*.
3. The app is Argo CD Application `bedrock-catalog/<name>` (project `catalog`) deploying into namespace `app-<name>`, synced automatically with prune and self-heal. *Edit* changes version and values; *Refresh now* asks Argo CD to re-check; *Delete* removes everything it deployed.

Rules the cluster enforces (ADR 0010): Pod Security baseline in `app-*` (no privileged, host path, host network or host port), services ClusterIP only. Publish a web UI with the chart's ingress values: class `traefik`, annotation `cert-manager.io/cluster-issuer: bedrock-ca`, host exactly `<app>.bedrock.<domain>` (the cluster refuses any other host, catch-all rules and Traefik IngressRoutes; app names such as argocd, portainer or console are reserved), TLS on with the same host. Keep data across deletes with `storageClass: bedrock-zfs-retain`; on the default `bedrock-zfs` deleting the app destroys its datasets. Apps that need more go through Git into `bedrock-apps` (`k8s/apps/user/README.md`). Errors from Argo CD (bad values, refused objects) show on the app's page; details in Argo CD or Headlamp.

## App store (v0.5)

*Apps → Discover* lists the TrueNAS apps catalog (stable and community trains) and the Unraid Community Applications feed (filter *Catalog*), with icon, screenshots, readme, categories and, for Unraid, the template's maintainer and pulls; apps with a **Bedrock** badge have a tested recipe (jellyfin, sonarr, radarr, lidarr, prowlarr, qbittorrent, navidrome, actual-budget, uptime-kuma, vaultwarden). Apps that cannot run here say why (Docker socket, devices, host network, several containers, capabilities beyond baseline) and have no Install button.

1. *Install* opens a form: app name, recipe questions, *Publish at* `<name>.bedrock.<domain>` (Ingress with a `bedrock-ca` certificate), NAS media (none, read-only, read-write) and its mount path, volumes (one ZFS dataset each on `bedrock-zfs`, or a temporary volume), and under *Container details* image, tag, port, user, env and memory limit.
2. The app is a normal catalog app (above) using chart `app-template`; the form is stored in annotation `bedrock.io/store-spec`.
3. *Configure* reopens the form; when the catalog has a newer tag, *Update* loads it. *Edit values* still works but turns *Configure* off for that app.

Unraid templates: appdata folders become ZFS volumes, share folders (`/mnt/user/…`, `/tv`, `/movies`…) the NAS media mount (at their common parent, else `/data`: point the app to folders under it), `PUID=568`, `PGID` the media group, `UMASK=002`. Templates are community-made and untested here: read the warnings on the install page. Several templates for one app (linuxserver, hotio, binhex…) are listed separately; linuxserver ones are the most predictable.

Media mounts `<node-ip>:/mnt/data/media` over NFSv4 with the pod in group `bedrock-nas` (gid 1600): new files are group-writable for SMB users. Deleting a store app deletes its datasets.

Snapshots: children of `data/media` are snapshotted (sanoid `recursive`); other new datasets are not until snapshot policies arrive. Shares and snapshot policies are next.
