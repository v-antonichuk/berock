# Git and Ansible are the source of truth for Node configuration

Ansible, run from the Control node, is the only thing that writes Node config (shares, exports, datasets, firewall, sanoid policies). Third-party UIs (Cockpit plugins, the future Console) do not edit config files directly; the Console changes inventory variables in Git and triggers Ansible. Rejected: making the Console the source of truth like TrueNAS, because two writers on the same files cause drift on every run. Dockge stack contents in `/opt/stacks` are the one deliberate exception: Ansible installs Dockge but never touches the stacks.

Superseded in part by ADR 0005: the Console owns user objects (shares, child datasets, NAS users, snapshot policies) on the Node; Ansible owns the platform. Cockpit is dropped.
