# Bedrock

Single-site homelab platform: NAS, container host and Kubernetes on bare-metal Debian machines, configured entirely from this repo.

## Language

**Bedrock**:
The whole platform and this repo. Names the project, not a machine.

**Node**:
One machine in Bedrock, named `bedrock-NN` (first is `bedrock-01`).

**Control node**:
The operator's Mac, where Ansible runs. It pushes configuration to Nodes over SSH; Nodes never pull.

**Cluster**:
The k3s Kubernetes cluster spanning Nodes, named `bedrock-k8s`.

**Service account**:
The `bedrock` user (fixed UID/GID 1500). Owns application data on the Pool and is the identity containers run as. Cannot log in and has no admin rights; administration is done by the admin user.

**Apps pool**:
The ZFS pool `apps` on the dedicated SSD (`nvme0n1`), mounted at `/mnt/apps`. Holds all Docker and Kubernetes data. Distinct from the Pool, which is HDD-backed and holds only media and backups.

**Console**:
The planned management web app (Go, TrueNAS-style) on each Node. Owns user objects (child datasets, shares, NAS users, snapshot policies) and shows server stats and cluster status; Ansible owns the platform (ADR 0005).

**Source of truth**:
The Git repo. Node configuration is only changed by running Ansible from the Control node.

**Pool**:
The HDD ZFS pool `data` on a Node, mounted at `/mnt/data`.
