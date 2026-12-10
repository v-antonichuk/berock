# Changelog

## [v0.2.0] - 09 Dec 2026

### Added
- `service_account` role: no-login `bedrock` user, UID/GID 1500, owner of application data
- `make first-run` (escalates with `su` until sudo is installed)

## [v0.1.0] - 09 Dec 2026

### Added
- Ansible project skeleton: inventory, `site.yml`, `preflight` and `bootstrap` roles
- Lint tooling (yamllint, ansible-lint), Makefile, CI workflow, Renovate config
- ADRs 0001-0003, `CONTEXT.md` glossary
