#!/usr/bin/env bash
# Check that plugins with an AUR package use the shared AUR files (ADR-005).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="$ROOT/templates/aur"
plugins=("$@")
if [ "${#plugins[@]}" -eq 0 ]; then
  plugins=(DankAIUsage DankCalendar DankSession)
fi
status=0
for plugin in "${plugins[@]}"; do
  case "$plugin" in /*) path="$plugin" ;; *) path="$ROOT/$plugin" ;; esac
  if [ ! -f "$path/plugin.json" ]; then
    echo "Invalid plugin $plugin: no plugin.json" >&2
    status=1
    continue
  fi
  if [ ! -f "$path/aur/PKGBUILD" ]; then
    echo "no AUR package $plugin"
    continue
  fi
  drift=0
  for file in .github/workflows/aur.yml scripts/aur-package.sh scripts/aur-publish.sh tests/test_aur_publish.sh; do
    if ! cmp -s "$TEMPLATE/$file" "$path/$file"; then
      echo "AUR drift: $plugin/$file" >&2
      drift=1
    fi
  done
  for file in scripts/aur-package.sh scripts/aur-publish.sh; do
    if [ ! -x "$path/$file" ]; then
      echo "not executable: $plugin/$file" >&2
      drift=1
    fi
  done
  if [ "$drift" -eq 0 ]; then echo "ok $plugin"; else status=1; fi
done
exit "$status"
