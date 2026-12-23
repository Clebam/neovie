#!/usr/bin/env bash
# Signed APK for the draft release that .github/workflows/release.yml creates. Usage: scripts/release-apk.sh <output folder>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
out="$(realpath -m "${1:?Usage: scripts/release-apk.sh <output folder>}")"
cd "$ROOT"
if [ -n "$(git status --porcelain)" ]; then
  echo "Commit your changes first." >&2
  exit 1
fi
full=$(sed -n 's/^version: *//p' app/pubspec.yaml)
name="${full%+*}"
build="${full#*+}"
notes="docs/releases/v$name.md"
[ -f "$notes" ] || { echo "Missing $notes" >&2; exit 1; }

# The binary keeps the path of the code: built from a clone in a neutral folder, on disk.
work=/var/tmp/neovie-release
rm -rf "$work"
trap 'rm -rf "$work"' EXIT
git clone --quiet "$ROOT" "$work"
ln -s "$(realpath -e "$ROOT/.toolchain")" "$work/.toolchain"
ln -s "$(realpath -e "$ROOT/app/android/key.properties")" "$work/app/android/key.properties"
cd "$work"
source ./env.sh

scripts/build-apk.sh --split-per-abi --target-platform android-arm64 \
  -P force-version-code-ignoring-abi=true \
  --dart-define=APP_VERSION="$name" --dart-define=BUILD_NUMBER="$build" \
  --dart-define=GIT_COMMIT="$(git rev-parse --short=7 HEAD)"

mkdir -p "$out"
cp app/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk "$out/neovie-$name.apk"
scripts/check-apk.sh "$out/neovie-$name.apk"
(cd "$out" && sha256sum "neovie-$name.apk" > SHA256SUMS && sha256sum --check SHA256SUMS)
cp "$notes" "$out/notes.md"
echo "Add it to the draft: gh release upload v$name '$out/neovie-$name.apk' '$out/SHA256SUMS' --repo Clebam/neovie"
