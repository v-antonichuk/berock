# Troubleshooting

## Problem: `make setup` fails with CERTIFICATE_VERIFY_FAILED
**Symptom**: `ansible-galaxy collection install` prints `unable to get local issuer certificate`; pip works.
**Cause**: the Python build has no CA bundle (python.org builds without "Install Certificates").
**Fix**: `certifi` is in `requirements.txt` and `make setup` exports `SSL_CERT_FILE` from it. For other tools run the same export.

## Problem: preflight fails with "X is unset"
**Symptom**: `site.yml` stops on the first task naming a `bedrock_*` variable.
**Cause**: `inventory/host_vars/bedrock-01.yml` is missing or still contains `CHANGE_ME`.
**Fix**: `cp inventory/host_vars/bedrock-01.yml.example inventory/host_vars/bedrock-01.yml` and fill every value.

## Problem: locked out of SSH after hardening
**Symptom**: key login fails, password login disabled.
**Cause**: `00-bedrock.conf` disabled passwords while the key was not in `authorized_keys`.
**Fix**: log in at the console, delete `/etc/ssh/sshd_config.d/00-bedrock.conf`, `systemctl reload ssh`, run `ssh-copy-id`. The role refuses to harden without a key, so this means the key was removed afterwards.
