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

Snapshots: children of `data/media` are snapshotted (sanoid `recursive`); other new datasets are not until snapshot policies arrive. Shares and snapshot policies are next.
