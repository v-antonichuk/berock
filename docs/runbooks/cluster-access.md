# Cluster access

## kubeconfig (mode 0600, root only)

```
ssh <admin>@<node-ip> 'sudo cat /etc/rancher/k3s/k3s.yaml' \
  | sed 's/127.0.0.1/<node-ip>/; s/: default/: bedrock-k8s/; s/name: default/name: bedrock-k8s/' > ~/.kube/bedrock-k8s.yaml
chmod 600 ~/.kube/bedrock-k8s.yaml && export KUBECONFIG=~/.kube/bedrock-k8s.yaml && kubectl get nodes
```

The API (6443) is reachable from the LAN only.

## Trust the local CA (once per device)

```
ssh <admin>@<node-ip> "sudo k3s kubectl -n bedrock-system get secret bedrock-ca-secret -o jsonpath='{.data.ca\.crt}'" | base64 -d > bedrock-ca.crt
```

Import `bedrock-ca.crt` into the OS or browser trust store. Certificates are issued by cert-manager (`ClusterIssuer bedrock-ca`).

## Names

`*.bedrock.avpit.net` must resolve to `<node-ip>` on your LAN resolver (one wildcard A record), or add `/etc/hosts` lines per service.

## Argo CD admin password

```
ssh <admin>@<node-ip> "sudo k3s kubectl -n bedrock-system get secret argocd-initial-admin-secret -o jsonpath='{.data.password}'" | base64 -d
```

Change it in the UI, then delete that secret.

## Headlamp token

Headlamp has no username or password; paste a token into "ID token". The token is cluster-admin and expires:

```
ssh <admin>@<node-ip> "sudo k3s kubectl -n bedrock-system create token headlamp --duration=24h"
```

## Portainer first login

Open `https://portainer.bedrock.<domain>` within 5 minutes of the pod starting. The setup screen asks for a setup token: `ssh <admin>@<node-ip> "sudo k3s kubectl -n bedrock-system logs deploy/portainer | grep -o 'setup_token=[0-9a-f]*'"`. Create the admin user, then enter the license. If it says the instance timed out:

```
ssh <admin>@<node-ip> "sudo k3s kubectl -n bedrock-system rollout restart deploy/portainer"
```

## Portainer environments

The cluster is environment `local` (Portainer runs in it); do not apply the wizard's agent manifest. Host Docker: *Environments → Add → Docker Standalone → Agent*, address `<node-ip>:9001`.

## Syncing infrastructure apps

Traefik, cert-manager, OpenEBS and `platform` sync manually (`prune: false`); Ansible only bootstraps them once. After a change to `k8s/values/*.yaml` or a chart version, review the diff in Argo CD and click Sync.
