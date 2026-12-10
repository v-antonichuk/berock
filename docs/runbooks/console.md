# Console access

1. Trust the Bedrock CA once (see `cluster-access.md`, "Trust the local CA"). The Console certificate is signed by it.
2. Open `https://<node-ip>:8443`, or `https://console.bedrock.<domain>:8443` once the wildcard DNS record exists.
3. Log in as `admin` with the password from the Node:

```
ssh <admin>@<node-ip> 'sudo cat /root/.bedrock-secrets/console-admin'
```

Rotate the password: on the Node, `sudo rm /root/.bedrock-secrets/console-admin /etc/bedrock-console/admin.hash`, then `make apply` and `sudo systemctl restart bedrock-console`.

Logs: `journalctl -u bedrock-console` (logins and failures with the client address). Lockout: 5 failures from one address block it for 15 minutes; a restart clears it.

The Console is read-only in v0.1. Changes to shares and datasets still go through `group_vars` and `make apply` until the write release (ADR 0005).
