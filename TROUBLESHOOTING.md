# Troubleshooting

## Problem: `make setup` fails with CERTIFICATE_VERIFY_FAILED
**Symptom**: `ansible-galaxy collection install` prints `unable to get local issuer certificate`; pip works.
**Cause**: the Python build has no CA bundle (python.org builds without "Install Certificates").
**Fix**: `certifi` is in `requirements.txt` and `make setup` exports `SSL_CERT_FILE` from it. For other tools run the same export.

## Problem: first run fails with "Timeout waiting for privilege escalation prompt"
**Symptom**: `make first-run` (become via `su`) is unreachable on a fresh Debian install without sudo.
**Cause**: Ansible 2.20 does not recognise the `su` prompt, although `su` works by hand.
**Fix**: install sudo once as root: `su -c 'apt-get install -y sudo'`, then `su -c 'echo "<user> ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/90-bedrock-admin; chmod 440 /etc/sudoers.d/90-bedrock-admin'`. Use `/usr/sbin/visudo -cf` to check it (`su` keeps a non-root PATH). Then `make apply`.

## Problem: `make check` fails on a package, service or file that does not exist yet
**Symptom**: dry run errors with "Failed to find required executable" or "Destination does not exist".
**Cause**: check mode does not install packages, so later tasks that need them cannot run.
**Fix**: guard such tasks with a `stat` register (see `roles/firewall`) and skip restart handlers in check mode.

## Problem: first request through Traefik returns 503
**Symptom**: right after a deployment rolls out, curl returns 503, then 200 a few seconds later.
**Cause**: Traefik has not yet learned the new Service endpoints.
**Fix**: retry for ~30 s (`tests/smoke-test.sh` does). Persistent 503 means the Service has no endpoints: `kubectl get endpoints`.

## Problem: Traefik logs "secret ...-tls does not exist" right after install
**Symptom**: `Error configuring TLS` for Argo CD and Headlamp at first sync.
**Cause**: Ingresses existed before cert-manager issued their certificates.
**Fix**: none needed; it clears within seconds. Check `kubectl get certificate -A`.

## Problem: `zfs set mountpoint` fails with "pool or dataset is busy"
**Symptom**: moving a pool root while children have their own explicit mountpoints.
**Cause**: the children stay mounted inside the parent.
**Fix**: `zfs unmount -a`, set every mountpoint, `zfs mount -a`.

## Problem: `kubectl logs` of a short-lived test pod is empty
**Symptom**: pod reaches Succeeded in seconds, logs are empty.
**Cause**: unknown; reproducible with one-shot `busybox` pods.
**Fix**: run `sleep 300` and use `kubectl exec` for the checks.

## Problem: preflight fails with "X is unset"
**Symptom**: `site.yml` stops on the first task naming a `bedrock_*` variable.
**Cause**: `inventory/host_vars/bedrock-01.yml` is missing or still contains `CHANGE_ME`.
**Fix**: `cp inventory/host_vars/bedrock-01.yml.example inventory/host_vars/bedrock-01.yml` and fill every value.

## Problem: locked out of SSH after hardening
**Symptom**: key login fails, password login disabled.
**Cause**: `00-bedrock.conf` disabled passwords while the key was not in `authorized_keys`.
**Fix**: log in at the console, delete `/etc/ssh/sshd_config.d/00-bedrock.conf`, `systemctl reload ssh`, run `ssh-copy-id`. The role refuses to harden without a key, so this means the key was removed afterwards.

## Problem: a config change does not take effect after a failed run
**Symptom**: the file on the Node is correct but the daemon still runs the old config (e.g. smbd listening on 139).
**Cause**: handlers are dropped when the play fails after notifying; the next run sees no change and does not notify again.
**Fix**: restart the service by hand once (`sudo systemctl restart smbd`), then re-run `make apply`.

## Problem: reboot test reports k3s or nfs-server "stopped" right after boot
**Symptom**: `service_facts` shows `stopped` for `nfs-server`, or for `k3s` in the first seconds after boot.
**Cause**: `nfs-server` is a oneshot unit, healthy as `active (exited)`; k3s stays `activating` while it starts.
**Fix**: check with `systemctl is-active` and retries (as `playbooks/reboot-test.yml` does). `nfsdctl: lockd configuration failure` in the nfs-server log is NFSv3 locking; harmless with v3 disabled.

## Problem: a Samba share comment is cut off at a comma
**Symptom**: `testparm -s` shows `comment = Backups (written by syncoid`.
**Cause**: the value was unquoted inside a YAML flow mapping (`{ ... }`), where a comma ends the value.
**Fix**: quote values containing commas in `bedrock_nas_shares`.

## Problem: Console shows "never scrubbed" or "scrub overdue"
**Symptom**: pool flagged on the Console overview.
**Cause**: Debian's `zfsutils-linux` cron scrubs all pools on the second Sunday of the month; a new pool waits for the next one.
**Fix**: none needed if the next second Sunday is close; otherwise `sudo zpool scrub <pool>`.

## Problem: `*.bedrock.<domain>` does not open, or the bare node IP returns 404
**Symptom**: the browser cannot find `argocd.bedrock.<domain>`; `https://<node-ip>/` answers 404.
**Cause**: the name does not resolve on that device; Traefik routes by host name, so an IP alone matches no route.
**Fix**: wildcard A record `*.bedrock.<domain>` → `<node-ip>` on the LAN resolver, or `/etc/hosts` lines per service.

## Problem: Console at `https://console.bedrock.<domain>/` returns 404
**Symptom**: 404 from Traefik.
**Cause**: the Console runs on the host on port 8443, not behind Traefik on 443.
**Fix**: open `https://console.bedrock.<domain>:8443`.

## Problem: Chrome shows an error page for Headlamp or Argo CD
**Symptom**: the page never loads; `curl` reports `unable to get local issuer certificate`.
**Cause**: the device does not trust the Bedrock Local CA.
**Fix**: import it as in `docs/runbooks/cluster-access.md` ("Trust the local CA"); on macOS `sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain bedrock-ca.crt`, then restart the browser. Adding it prompts for the Mac password, not a Bedrock one.

## Problem: Portainer pod in CrashLoopBackOff, "invalid url for trusted origin"
**Symptom**: `failed to build server ... trusted_origin: "portainer.bedrock.<domain>"`.
**Cause**: Portainer 2.45 parses `--trusted-origins` as URLs; the chart's bare-host example is rejected.
**Fix**: `trusted_origins.domains: https://portainer.bedrock.<domain>` in `k8s/values/portainer.yaml`.

## Problem: Portainer "License key is expired or revoked"
**Symptom**: the license is refused on setup.
**Cause**: the key itself (old subscription or reissued key); clock and outbound access were fine.
**Fix**: get the current key from the Portainer account; the setup screen also needs the setup token from the pod log (runbook).

## Problem: Portainer agent port 9001 open to the LAN
**Symptom**: `nc -z <node-ip> 9001` succeeds from the LAN although ufw has no rule for it.
**Cause**: Portainer's wizard manifest `portainer-agent-k8s-lb` creates a LoadBalancer; k3s servicelb DNATs node port 9001 before ufw and also hides the host Docker agent.
**Fix**: `kubectl delete ns portainer; kubectl delete clusterrolebinding portainer-crb-clusteradmin`; use environment `local` for the cluster.

## Problem: Console app stays OutOfSync, "ValidatingAdmissionPolicy 'bedrock-app-service-type' ... denied"
**Symptom**: the app page shows a SyncError naming a Service.
**Cause**: the chart creates a LoadBalancer or NodePort service; `app-*` namespaces allow ClusterIP only (servicelb would publish it on the LAN past UFW).
**Fix**: set the chart's service type to `ClusterIP` in the app's values and publish it through an Ingress (ADR 0010).

## Problem: Console app pods refused, "violates PodSecurity baseline"
**Symptom**: Deployment healthy in Argo CD but no pods; events show `forbidden: violates PodSecurity "baseline:latest"`.
**Cause**: the chart asks for privileged mode, host paths, host network or host ports, which `app-*` namespaces refuse.
**Fix**: turn those options off in the values; if the app really needs them, deploy it through Git into `bedrock-apps` (`k8s/apps/user/README.md`).

## Problem: Console app SyncError "Ingress hosts in app-<name> must be exactly <name>.bedrock.<domain>"
**Symptom**: the app page shows a SyncError from `bedrock-app-hostnames` naming an Ingress, Certificate or IngressRoute.
**Cause**: the chart publishes another hostname, a catch-all rule, or a Traefik/Gateway route; or the app name is reserved (argocd, portainer, console and other platform names).
**Fix**: set the chart's ingress host (and TLS host) to `<name>.bedrock.<domain>` and use a plain Ingress; rename the app if its name is reserved (ADR 0010).

## Problem: store app pod stuck in ContainerCreating with an NFS mount error
**Symptom**: `kubectl -n app-<name> describe pod` shows `mount.nfs: access denied` or a timeout for the `media` volume.
**Cause**: the kubelet mounts as the Node; the export allows only `bedrock_lan_cidr`, or `nfs-server` is down.
**Fix**: `exportfs -v` on the Node must list `/mnt/data/media` for the LAN CIDR containing the Node's address; `systemctl status nfs-server`; re-run `make apply --tags nas`.
