#!/usr/bin/env bash
# End-to-end check: Ingress reachable, PVC is a ZFS dataset, cleanup works.
# Usage: NODE=user@host tests/smoke-test.sh
set -euo pipefail
: "${NODE:?set NODE=user@host}"
host=smoke.bedrock.avpit.net
ip=${NODE#*@}
root=apps/engine/k8s-volumes

node() { ssh -o BatchMode=yes "$NODE" "$@"; }
kube() { node sudo k3s kubectl "$@"; }
cleanup() { kube delete -f - --ignore-not-found --wait=true <k8s/smoke/test.yaml >/dev/null 2>&1 || true; }
trap cleanup EXIT

kube apply -f - <k8s/smoke/test.yaml
kube -n bedrock-apps rollout status deploy/smoke --timeout=300s

# The first requests can 503 while Traefik learns the new Service; retry before failing.
body=
for _ in $(seq 1 15); do
  body=$(curl -sS --max-time 10 -H "Host: $host" "http://$ip/" || true)
  [[ $body == *bedrock-smoke-ok* ]] && break
  sleep 2
done
[[ $body == *bedrock-smoke-ok* ]] || { echo "FAIL: not reachable through Traefik, last body: $body" >&2; exit 1; }
echo "ok: reachable through Traefik ($host)"

pv=$(kube -n bedrock-apps get pvc smoke-data -o jsonpath='{.spec.volumeName}')
type=$(node sudo zfs list -H -o type "$root/$pv")
[[ $type == filesystem ]] || { echo "FAIL: $root/$pv is not a ZFS filesystem" >&2; exit 1; }
echo "ok: PVC is the ZFS dataset $root/$pv"

cleanup
for _ in $(seq 1 30); do
  if ! node sudo zfs list -H -o name "$root/$pv" >/dev/null 2>&1; then
    echo "ok: dataset removed after cleanup"
    trap - EXIT
    exit 0
  fi
  sleep 2
done
echo "FAIL: dataset $root/$pv still exists after cleanup" >&2
exit 1
