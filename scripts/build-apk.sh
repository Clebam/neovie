#!/usr/bin/env bash
# Release APK through capped.sh, Gradle daemon stopped at the end. Usage: scripts/build-apk.sh <flutter build apk options>
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ -n "$NEOVIE_CAPPED" ] || exec "$ROOT/scripts/capped.sh" "${NEOVIE_BUILD_MEMORY:-10G}" "$0" "$@"
cd "$ROOT" && source ./env.sh && cd app
flutter build apk --release "$@"; rc=$?
(cd android && ./gradlew --stop >/dev/null)
exit $rc
