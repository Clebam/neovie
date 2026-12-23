#!/usr/bin/env bash
# Idempotent install of the Néovie toolchain into .toolchain/ (no root needed).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/env.sh"
DL="$TC/downloads"; mkdir -p "$DL" "$TC"

JDK_URL="https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.13.1%2B2/OpenJDK21U-jdk_x64_linux_hotspot_21.0.13.1_2.tar.gz"
JDK_SHA="bb8a93f9ae6e7a693b2b721e85dbeff26ae1a77447985a8d7afcdd9c7cf6222e"
FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.4-stable.tar.xz"
CMDLINE_URL="https://dl.google.com/android/repository/commandlinetools-linux-17093898_latest.zip"
API=36
SDK_PKGS=(platform-tools "platforms;android-$API" "build-tools;$API.0.0" emulator "system-images;android-$API;google_apis;x86_64")
SYSLIBS=(libnss3 libnspr4 libpulse0 libxcomposite1 libxcursor1 libxi6 libxtst6 libxdamage1 libxrandr2 libxfixes3 libasyncns0 libsndfile1 libflac14 libvorbisenc2 libvorbis0a libogg0 libopus0 libmpg123-0t64 libmp3lame0)

fetch() { [ -s "$DL/$2" ] || curl -fL --retry 3 -o "$DL/$2" "$1"; }

if [ ! -x "$JAVA_HOME/bin/java" ]; then
  fetch "$JDK_URL" jdk.tar.gz
  echo "$JDK_SHA  $DL/jdk.tar.gz" | sha256sum -c -
  mkdir -p "$JAVA_HOME" && tar -xzf "$DL/jdk.tar.gz" -C "$JAVA_HOME" --strip-components=1
fi

if [ ! -x "$FLUTTER_ROOT/bin/flutter" ]; then
  fetch "$FLUTTER_URL" flutter.tar.xz
  tar -xJf "$DL/flutter.tar.xz" -C "$TC"
fi

if [ ! -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
  fetch "$CMDLINE_URL" cmdline-tools.zip
  rm -rf "$DL/cmdline-tmp" && unzip -q "$DL/cmdline-tools.zip" -d "$DL/cmdline-tmp"
  mkdir -p "$ANDROID_HOME/cmdline-tools" && mv "$DL/cmdline-tmp/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
fi
yes | sdkmanager --licenses >/dev/null || true
sdkmanager --install "${SDK_PKGS[@]}"

if [ ! -d "$TC/syslibs/usr" ]; then
  # Private apt lists: system ones may be stale and refreshing them needs root.
  APT="$TC/apt"; mkdir -p "$APT/lists/partial" "$APT/cache/archives/partial" "$DL/debs"
  APT_OPTS=(-o "Dir::State::Lists=$APT/lists" -o "Dir::Cache=$APT/cache" -o Debug::NoLocking=1)
  apt-get "${APT_OPTS[@]}" update >/dev/null 2>&1 || true
  (cd "$DL/debs" && apt-get "${APT_OPTS[@]}" download "${SYSLIBS[@]}")
  for d in "$DL"/debs/*.deb; do dpkg -x "$d" "$TC/syslibs"; done
fi

flutter config --no-analytics --android-sdk "$ANDROID_HOME" --jdk-dir "$JAVA_HOME" >/dev/null
dart --disable-analytics >/dev/null 2>&1 || true
flutter precache --android
echo "Toolchain OK"
