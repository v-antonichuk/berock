# Console app store installs TrueNAS catalog apps through app-template

The operator wants TrueNAS-style apps: browse with screenshots and readme, install and configure with a form, data on ZFS, media from the NAS. ADR 0010 deploys any chart but needs hand-written values.

Decision: Console v0.5 (bedrock-console ADR 0004) reads the TrueNAS apps catalog for metadata and each app's compose template for image, port, env and volumes, and renders values for the bjw-s `app-template` chart (pin `bedrock_versions.app_template_chart`). Installs are normal `catalog` Applications, so every ADR 0010 fence applies. Ten apps have tested recipes; other single-container apps get a derived form; apps needing more than Pod Security baseline are listed but not installable. Each volume is a `bedrock-zfs` PVC; the NAS `media` share mounts over NFSv4 from the Node's LAN address (kubelet mounts as the Node, inside the export's LAN CIDR) with the pod in group `bedrock-nas` (`bedrock_nas_gid`). The `console` role passes `apps_domain`, `nfs_server`, `media_export`, `media_gid`, `timezone` and the chart version in `config.json`.

Rejected: TrueCharts per-app charts (values differ per chart, no common form); host-path media mounts (refused by baseline, ADR 0010); a second NFS export for pods (the LAN export already covers the Node).

Update (v0.26.0): Console v0.6 adds the Unraid Community Applications feed as a second catalog (bedrock-console ADR 0005); its templates go through the same Spec and fences.

Consequences: media is reachable read-write by any store app the operator gives `rw`; files keep group `bedrock-nas`. App data on `bedrock-zfs` is deleted with the app. Recipes are re-tested when upstream images change.
