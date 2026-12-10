# Traefik replaces ingress-nginx as the ingress controller

The original brief fixed ingress-nginx, but the Kubernetes project retired it in March 2026 (no further releases or security fixes). We install Traefik from its own Helm chart via Argo CD, keeping `--disable=traefik` so the k3s-bundled copy does not compete for ownership (ADR 0002). Plain `Ingress` resources and cert-manager annotations keep working; Gateway API is the documented later path. Rejected: Gateway API controllers from day one (more concepts, thinner chart support) and staying on ingress-nginx (unpatched).
