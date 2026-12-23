#!/usr/bin/env bash
# Runs one heavy command (tests, build, emulator) at a time, with a memory limit:
# above the limit only this command is killed, and nothing it started is left running.
# Usage: scripts/capped.sh <limit, e.g. 9G> <command...>
LIMIT=$1; shift
exec 9>/tmp/neovie-heavy.lock
flock -n 9 || { echo "Another heavy command is in progress."; exit 2; }
free=$(awk '/MemAvailable/{print $2 * 1024}' /proc/meminfo)
[ "$free" -ge "$(numfmt --from=iec "$LIMIT")" ] || { echo "Less than $LIMIT of memory available."; exit 2; }
UNIT=neovie-heavy-$$.scope
NEOVIE_CAPPED=1 systemd-run --user --scope -q --unit="$UNIT" -p MemoryMax="$LIMIT" \
  -p MemorySwapMax=0 -p OOMPolicy=continue "$@" 9>&-
rc=$?
systemctl --user stop "$UNIT" 2>/dev/null
exit $rc
