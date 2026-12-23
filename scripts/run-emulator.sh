#!/usr/bin/env bash
# Start the Néovie AVD (creates it if missing). Usage: scripts/run-emulator.sh [-headless]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ -n "${NEOVIE_CAPPED:-}" ] || exec "$ROOT/scripts/capped.sh" "${NEOVIE_EMULATOR_MEMORY:-7G}" "$0" "$@"
. "$ROOT/env.sh"
AVD=neovie_api36
IMG="system-images;android-36;google_apis;x86_64"
if ! avdmanager list avd -c | grep -qx "$AVD"; then
  echo no | avdmanager create avd -n "$AVD" -k "$IMG" -d pixel_6 >/dev/null
  printf 'hw.ramSize=2048\nhw.keyboard=yes\n' >> "$ANDROID_AVD_HOME/$AVD.avd/config.ini"
fi
EXTRA=()
[ "${1:-}" = "-headless" ] && EXTRA=(-no-window -no-audio)
# Software GPU: host GPU through WSLg crashes the emulator when Flutter (Impeller) starts.
exec emulator -avd "$AVD" -gpu swiftshader -no-snapshot-save -no-boot-anim "${EXTRA[@]}"
