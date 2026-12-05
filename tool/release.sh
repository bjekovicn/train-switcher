#!/usr/bin/env bash
# Pushes develop and starts the "Android Release Build" workflow on GitHub for the chosen Play track, so nothing has to
# be clicked on github.com. Usage: tool/release.sh [skip|internal|closed-testing]   (default: closed-testing)
# Open testing and production are deliberately not possible from here: start those by hand on GitHub.
set -euo pipefail

track="${1:-closed-testing}"
case "$track" in
  skip | internal | closed-testing) ;;
  *)
    echo "Unknown or not allowed track '$track'. Use: skip, internal or closed-testing." >&2
    exit 1
    ;;
esac

branch="$(git rev-parse --abbrev-ref HEAD)"
if [ "$branch" != "develop" ]; then
  echo "You are on '$branch'. Releases are started from develop." >&2
  exit 1
fi
if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  echo "There are uncommitted changes. Commit them first, so the release contains what you tested." >&2
  exit 1
fi

git push origin develop
gh workflow run android-release.yml --ref develop \
  -f deploy_to_play="$track" -f run_checks=true -f release_status=completed
sleep 5
echo "Started the release for '$track'. Latest run:"
gh run list --workflow android-release.yml --limit 1
