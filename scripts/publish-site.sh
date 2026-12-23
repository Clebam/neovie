#!/usr/bin/env bash
# Publishes site/ alone to the gh-pages branch of Clebam/neovie, as its only commit: no old version stays.
# Usage: scripts/publish-site.sh [repo URL or path]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO="${1:-https://github.com/Clebam/neovie.git}"
NAME="Clebam"
EMAIL="30234541+Clebam@users.noreply.github.com"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
remote() { git -C "$TMP" -c credential.helper= -c credential.helper='!gh auth git-credential' "$@"; }

git -C "$TMP" init --quiet -b gh-pages
git -C "$TMP" remote add origin "$REPO"
ONLINE="$(remote ls-remote origin refs/heads/gh-pages | cut -f1)"
cp -r "$ROOT"/site/. "$TMP"/
touch "$TMP/.nojekyll"
git -C "$TMP" add -A
git -C "$TMP" -c user.name="$NAME" -c user.email="$EMAIL" commit --quiet -m "site: update"
if [ -n "$ONLINE" ]; then
  remote fetch --quiet origin gh-pages
  if git -C "$TMP" diff --quiet "$ONLINE" HEAD && [ "$(git -C "$TMP" rev-list --count "$ONLINE")" = 1 ]; then
    echo "nothing to publish"; exit 0
  fi
fi
remote push --quiet --force-with-lease="gh-pages:$ONLINE" origin gh-pages
echo "published: https://clebam.github.io/neovie/"
