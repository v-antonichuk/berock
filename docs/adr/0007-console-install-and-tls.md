# The Console is a pinned release, served on the LAN with a Bedrock CA certificate

The Console (ADR 0005) lives in its own public repo, `bedrock-console`. It must keep working when k3s is down, so it cannot sit behind Traefik, but it should still present a certificate browsers can trust once the Bedrock CA is imported.

Decision: the `console` role installs the tagged release tarball with the SHA256 pinned in `versions.yml` (same pattern as Prometheus), runs it as the unprivileged `console` user under a systemd sandbox (`DeviceAllow=/dev/zfs` only, no capabilities), and serves HTTPS on `<lan-ip>:8443`, which UFW opens to the LAN only. Ansible applies a cert-manager `Certificate` from the `bedrock-ca` ClusterIssuer (1 year, DNS names plus the LAN IP, kept out of Git by templating) and a read-only ServiceAccount, then copies the issued key pair and token to `/etc/bedrock-console`. The Console reloads the certificate file when it changes. The admin password is generated once on the Node into `/root/.bedrock-secrets/console-admin`; only its argon2id hash is readable by the service.

Rejected: Traefik ingress (fails with the cluster), a self-signed certificate (a second trust root to import), the Console fetching its own certificate from the API (wider RBAC, more code in v0.1).

Consequences: certificate renewal reaches the host only on `make apply` (cert-manager renews 30 days before expiry; the Console logs a warning in that window). If the cluster is down on the very first apply, the role warns and does not start the Console.
