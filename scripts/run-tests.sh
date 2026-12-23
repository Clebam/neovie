#!/usr/bin/env bash
# Runs the flutter tests: all of them in NEOVIE_TEST_SHARDS shards (default 3), or the given files,
# NEOVIE_TEST_JOBS at once (default 3), with a timeout (a failing widget test can freeze its file).
# Goes through capped.sh, limited to NEOVIE_TEST_MEMORY (default 11G).
# Usage: scripts/run-tests.sh [test files relative to app/...]
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ -n "$NEOVIE_CAPPED" ] || exec "$ROOT/scripts/capped.sh" "${NEOVIE_TEST_MEMORY:-11G}" "$0" "$@"
cd "$ROOT" && source ./env.sh && cd app
export T=${NEOVIE_TEST_TIMEOUT:-300}
export OUT; OUT=$(mktemp -d); trap 'rm -rf "$OUT"' EXIT
run() {
  log="$OUT/$1"; name=$2; shift 2
  # The define gives each parallel process its own compiler cache: a shared one gets corrupted.
  timeout "$T" flutter test --dart-define=NEOVIE_TEST_SLOT="$SLOT" "$@" >"$log" 2>&1; rc=$?
  tests=$(grep -oE '\+[0-9]+' "$log" | tail -1)
  if [ $rc -eq 0 ] && grep -q "All tests passed!" "$log"; then echo "$name $tests" >>"$OUT/pass"; exit; fi
  echo "$name (rc=$rc)" >>"$OUT/fail"
  { echo "=== FAIL $name"; grep -E "Expected|Actual|Which|══|Exception|Error|overflowed|No tests ran|line [0-9]+|test/.*dart [0-9]+:[0-9]+|\[E\]" "$log" | head -60; } >"$log.short"
  cat "$log.short"
}
export -f run
touch "$OUT/pass" "$OUT/fail"
if [ $# -eq 0 ]; then
  n=${NEOVIE_TEST_SHARDS:-3}
  # Builds the shared test assets before the shards start.
  flutter test --dart-define=NEOVIE_TEST_SLOT=0 test/screen_title_test.dart >/dev/null 2>&1
  seq 0 $((n - 1)) | xargs -P "$n" --process-slot-var=SLOT -I{} bash -c 'run "$1" "shard $1" -j 3 --total-shards "$2" --shard-index "$1"' _ {} "$n"
else
  printf '%s\0' "$@" | xargs -0 -P "${NEOVIE_TEST_JOBS:-3}" --process-slot-var=SLOT -I{} bash -c 'run "${1//\//_}" "$1" "$1"' _ {}
fi
echo "PASS $(wc -l <"$OUT/pass") FAIL $(wc -l <"$OUT/fail")"
sort "$OUT/pass" | sed 's/^/  ok /'; sed 's/^/  KO /' "$OUT/fail"
CG=/sys/fs/cgroup$(cut -d: -f3 /proc/self/cgroup)
echo "memory peak $(($(cat "$CG/memory.peak") / 1048576)) MB, killed for memory: $(awk '$1=="oom_kill"{print $2}' "$CG/memory.events")"
[ ! -s "$OUT/fail" ]
