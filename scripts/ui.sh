#!/usr/bin/env bash
# adb helper for exploratory sessions on the emulator. Usage: scripts/ui.sh <cmd> [args]
#   dump                 list visible nodes: "x y | label" (Flutter semantics via uiautomator)
#   tap <text>           tap the first node whose label contains <text> (case-insensitive); tap =<label> for an exact label
#   tapxy <x> <y>        tap coordinates
#   type <text>          type ASCII text (spaces allowed)
#   key <BACK|ENTER|HOME|...>
#   shot <name>          screenshot to /tmp/neovie_shots/<name>.png
#   launch | kill | clear  start app, force-stop, wipe app data
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/env.sh"
PKG="${NEOVIE_PKG:-io.github.clebam.neovie}"
XML=/tmp/neovie_ui.xml

dump_xml() {
  rm -f "$XML"
  adb shell 'rm -f /sdcard/ui.xml; uiautomator dump /sdcard/ui.xml' >/dev/null 2>&1
  adb pull /sdcard/ui.xml "$XML" >/dev/null 2>&1
}

nodes() {
  dump_xml
  python3 -I - "$XML" <<'EOF'
import re, sys, xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
for n in root.iter('node'):
    edit = n.get('class','').endswith('EditText')
    label = (n.get('content-desc') or n.get('text') or (n.get('hint') if edit else '') or ('<field>' if edit else '')).replace('\n', ' / ').replace('\u00a0', ' ').replace('\u202f', ' ').strip()
    if not label:
        continue
    x1, y1, x2, y2 = map(int, re.findall(r'\d+', n.get('bounds')))
    flags = ''.join(f for f, k in (('C', 'clickable'), ('S', 'scrollable'), ('K', 'checked'), ('L', 'selected'), ('F', 'focused')) if n.get(k) == 'true')
    flags += ('E' if edit else '') + ('x' if n.get('enabled') == 'false' else '')
    print(f"{(x1+x2)//2} {(y1+y2)//2} {flags:4}| {label}")
EOF
}

case "${1:-}" in
  dump) nodes ;;
  tap)
    if [ "${2:0:1}" = "=" ]; then line=$(nodes | awk -v t="${2:1}" -F'\\| ' '$2 == t {print; exit}'); else line=$(nodes | grep -i -m1 -F -- "$2" || true); fi
    [ -n "$line" ] || { echo "not found: $2" >&2; exit 1; }
    set -- $line; adb shell input tap "$1" "$2"; echo "tapped: $line" ;;
  tapxy) adb shell input tap "$2" "$3" ;;
  type) adb shell input text "$(printf '%s' "$2" | sed 's/ /%s/g')" ;;
  key) adb shell input keyevent "KEYCODE_$2" ;;
  shot) mkdir -p /tmp/neovie_shots; adb exec-out screencap -p > "/tmp/neovie_shots/$2.png"; echo "/tmp/neovie_shots/$2.png" ;;
  launch) adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 5 ;;
  kill) adb shell am force-stop "$PKG" ;;
  clear) adb shell pm clear "$PKG" ;;
  *) sed -n '2,10p' "$0"; exit 1 ;;
esac
