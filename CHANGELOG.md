# Changelog

## [v0.3.0] - 09 Dec 2026

### Added
- `base` role: packages, unattended-upgrades (no auto-reboot), smartd (daily short, weekly long test), NUT stub
- `firewall` role: UFW default-deny, LAN-only `bedrock_firewall_lan_tcp` (SSH for now)

### Changed
- README status updated; first-run `su` limitation documented

## [v0.2.0] - 09 Dec 2026

### Added
- `service_account` role: no-login `bedrock` user, UID/GID 1500, owner of application data
- `make first-run` (escalates with `su` until sudo is installed)

## [v0.1.0] - 09 Dec 2026

### Added
- Ansible project skeleton: inventory, `site.yml`, `preflight` and `bootstrap` roles
- Lint tooling (yamllint, ansible-lint), Makefile, CI workflow, Renovate config
- ADRs 0001-0003, `CONTEXT.md` glossary
