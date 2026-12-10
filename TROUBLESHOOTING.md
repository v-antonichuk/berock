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

## Problem: preflight fails with "X is unset"
**Symptom**: `site.yml` stops on the first task naming a `bedrock_*` variable.
**Cause**: `inventory/host_vars/bedrock-01.yml` is missing or still contains `CHANGE_ME`.
**Fix**: `cp inventory/host_vars/bedrock-01.yml.example inventory/host_vars/bedrock-01.yml` and fill every value.

## Problem: locked out of SSH after hardening
**Symptom**: key login fails, password login disabled.
**Cause**: `00-bedrock.conf` disabled passwords while the key was not in `authorized_keys`.
**Fix**: log in at the console, delete `/etc/ssh/sshd_config.d/00-bedrock.conf`, `systemctl reload ssh`, run `ssh-copy-id`. The role refuses to harden without a key, so this means the key was removed afterwards.
