#!/usr/bin/env bash
# Checks a release APK before it is shared: signing key, no network permission, 16 KB pages, no path of this computer. Usage: scripts/check-apk.sh <apk>
set -euo pipefail
apk=$1
expected=de0499c2be973b4b7168e545dbc5191ce4b671d279df9124206a925a3dff604e
command -v readelf > /dev/null || { echo "readelf is missing" >&2; exit 1; }
tools=$(find "$ANDROID_HOME/build-tools" -mindepth 1 -maxdepth 1 | sort -V | tail -1)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail() { echo "REFUSED: $1" >&2; exit 1; }

certificate=$("$tools/apksigner" verify --print-certs "$apk" | sed -n 's/.*certificate SHA-256 digest: //p')
[ "$certificate" = "$expected" ] || fail "signed with another key ($certificate)"

"$tools/aapt2" dump badging "$apk" > "$work/badging"
! grep -q "android.permission.INTERNET'" "$work/badging" || fail "asks for the INTERNET permission"

"$tools/zipalign" -c -P 16 4 "$apk" || fail "native libraries not aligned on 16 KB in the archive"
unzip -q "$apk" 'lib/*' -d "$work"
while read -r library; do
  for alignment in $(readelf -lW "$library" | awk '$1 == "LOAD" { print $NF }'); do
    [ $((alignment)) -ge 16384 ] || fail "$(basename "$library") is built for 4 KB pages"
  done
done < <(find "$work/lib/arm64-v8a" "$work/lib/x86_64" -name '*.so' 2>/dev/null)
if [ -z "${CI:-}" ] && unzip -p "$apk" | grep -acF "$HOME/" > /dev/null; then fail "contains a path of this computer"; fi

sed -n "s/^package: name='\([^']*\)' versionCode='\([^']*\)' versionName='\([^']*\)'.*/\1 \3 (\2)/p" "$work/badging"
echo "certificate SHA-256: $certificate"
sha256sum "$apk"
