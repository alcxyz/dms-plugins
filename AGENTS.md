# DMS Plugin Repo Rules

Owned plugin repositories are cloned as nested git repositories under this repo.
DankDisplayControl is an upstream fork; its canonical local clone lives in
`~/src/forks/` and may be linked here for navigation. A linked fork is not an
owned plugin and is excluded from owned workflow and build-identity checks
(ADR-004). DankCalculator, WorldClock and DMS-Screenshot have no fork: the
flake pins their upstreams. The checks still exclude the DankCalculator and
WorldClock names.

The aggregator repo keeps policy and templates; each owned plugin repo keeps its own
self-contained workflow files so forks continue to work without depending on a
central reusable workflow.

This plugin set is GitHub-first per
`~/src/infra/gitops/docs/repo-hosting-policy.md`: GitHub is canonical for
branches, pull requests, releases, issues, and public workflow state. Forgejo
mirrors are secondary continuity copies, not the normal push target.

When creating or modifying an owned plugin:

- make changes on `dev`; do not push directly to `main`;
- never add `Co-authored-by`, `Co-committed-by`, or other AI attribution to
  commits, squash-merge messages, or pull request descriptions, and never
  commit under an AI or tool identity (see the Commits rules in
  `~/AGENTS.md`);
- push `dev` to the GitHub `origin` only; do not dual-push to Forgejo;
- keep `.github/workflows/ci.yml` byte-for-byte aligned with
  `templates/github/workflows/plugin-ci.yml`;
- keep aggregate automation in GitHub Actions and have it update `dev`, not
  `main`;
- do not invent repo-specific release logic unless an ADR documents why;
- use `test.sh` for plugin-specific shell/QML checks when present;
- use `go.mod` and `go-version-file` for Go plugins;
- validate `plugin.json` and semver in CI;
- release from `main` only using `plugin.json` version tags;
- keep `CHANGELOG.md` in the Keep a Changelog form from `templates/CHANGELOG.md`;
  add a user-facing sentence under `[Unreleased]` with every feature or fix,
  and make a release one commit that bumps `plugin.json`, dates the section,
  and starts a new empty `[Unreleased]` (ADR-003); CI refuses releases without
  a non-empty section for the manifest version;
- fix or backfill published release notes with
  `scripts/publish-release-notes.sh <plugin> [tags...]`, never by hand-editing
  the GitHub release;
- promote the plugin's `dev` to `main` through a GitHub pull request,
  squash-merged with an explicit subject and body; its head is `dev` itself, so
  never pass `--delete-branch`. Afterwards merge `origin/main` back into `dev`
  and push. `pr-review` on the promotion reviews the whole `main...dev` diff,
  so expect findings on features already reviewed; land fixes on `dev` before
  merging. (The aggregate repo's own automated promotion uses a merge commit.);
- run `scripts/check-plugin-ci.sh` before finishing pipeline work.
- keep build identity copies aligned with `templates/build-identity/` and run
  `scripts/check-build-identity.sh` when changing plugin packaging; stamp only
  packaged manifests, never the tracked release version.
- keep the AUR files of plugins with a package aligned with `templates/aur/` and
  run `scripts/check-aur-package.sh` when changing them (ADR-005).
