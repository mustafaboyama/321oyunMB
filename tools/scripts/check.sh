#!/usr/bin/env bash
# Runs the same checks CI runs, locally, from the repo root.
# Usage: ./tools/scripts/check.sh
set -euo pipefail

cd "$(dirname "$0")/../.."

echo "==> flutter pub get"
fvm flutter pub get

echo "==> dart format --set-exit-if-changed"
fvm dart format --output=none --set-exit-if-changed .

echo "==> flutter analyze"
fvm flutter analyze

echo "==> flutter test (game_app)"
(cd apps/game_app && fvm flutter test)

echo "==> flutter test (admin_app)"
(cd apps/admin_app && fvm flutter test)

echo "==> dart/flutter test (packages)"
for pkg in packages/*/; do
  name="$(basename "$pkg")"
  if [ -f "$pkg/pubspec.yaml" ] && grep -q "sdk: flutter" "$pkg/pubspec.yaml"; then
    echo "  -- $name (flutter test)"
    (cd "$pkg" && fvm flutter test)
  elif [ -d "$pkg/test" ]; then
    echo "  -- $name (dart test)"
    (cd "$pkg" && fvm dart test)
  fi
done

echo "All checks passed."
