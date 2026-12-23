#!/usr/bin/env bash
# Remove the Néovie toolchain (keeps the source code).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
rm -rf "$ROOT/.toolchain"
rmdir "$HOME/.java/.userPrefs" "$HOME/.java" 2>/dev/null || true  # empty Java prefs dir created by sdkmanager
echo "adb and the emulator also write to ~/.android (adb keys, emulator state): remove it if no other Android tool uses it."
echo "Toolchain removed. To also drop KVM access: sudo gpasswd -d $USER kvm"
