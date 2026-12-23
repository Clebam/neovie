#!/usr/bin/env bash
# Refreshes app/assets/drugs.json from the public drug database; keeps the current file when the new one looks wrong.
# Usage: scripts/bdpm-update.sh [summary.md]   (exit code: 0 = updated, 3 = nothing new, other = refused)
set -euo pipefail
cd "$(dirname "$0")/.."
site=https://base-donnees-publique.medicaments.gouv.fr/download/file
current=app/assets/drugs.json
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

for file in CIS_bdpm:12 CIS_COMPO_bdpm:8 CIS_CIP_bdpm:13; do
  name=${file%:*}.txt columns=${file#*:}
  curl --fail --silent --show-error --location --retry 3 --max-time 300 \
    --output "$work/$name" "$site/$name"
  if [ "$(wc -l < "$work/$name")" -lt 10000 ] ||
    ! head -20 "$work/$name" | LC_ALL=C awk -F'\t' -v n="$columns" 'NF < n { bad = 1 } END { exit bad }'; then
    echo "$name: unexpected content, nothing changed." >&2
    exit 1
  fi
done

python3 -I scripts/bdpm_extract.py "$work" "$work/drugs.json" "$(date +%d/%m/%Y)" >&2
status=0
python3 -I scripts/bdpm_check.py "$current" "$work/drugs.json" > "$work/summary.md" || status=$?
cat "$work/summary.md"
[ $# -eq 0 ] || cp "$work/summary.md" "$1"
[ "$status" -eq 0 ] && cp "$work/drugs.json" "$current"
exit "$status"
