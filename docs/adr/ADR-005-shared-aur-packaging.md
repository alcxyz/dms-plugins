# ADR-005: Shared AUR packaging for plugins with a helper

## Status

Accepted. 2026-12-27.

## Context

DankAIUsage, DankCalendar and DankSession need a Go helper. Without Nix, Arch
Linux users had to build it by hand, while the other plugins are only files that
DMS can install itself. Three copies of the same publishing logic would drift.

## Decision

- Publish an AUR package named `dux-shell-plugin-<name>` for plugins with a
  helper. Do not package plugins without one.
- Keep the workflow, scripts and test in `templates/aur/`. Plugins with
  `aur/PKGBUILD` store identical copies. The files in `aur/` are specific to each
  plugin.
- Keep this out of the canonical `ci.yml` ([ADR-001](ADR-001-owned-plugin-ci-standard.md)).
  The AUR workflow runs after it, and only plugins that publish a package need
  the `AUR_KEY` secret.
- `scripts/check-aur-package.sh` checks the copies, also in CI.

## Alternatives and consequences

A reusable workflow would remove the copies, but ties forks to this repository,
which ADR-001 avoids. A change to a shared file must be copied to every plugin
with a package. Each plugin's own AUR ADR records how its package is built.
