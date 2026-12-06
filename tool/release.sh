#!/usr/bin/env bash
# Starts the "Android Release Build" workflow on GitHub for the chosen Play track, so nothing has to
# be clicked on github.com. Usage: tool/release.sh [skip|internal|closed-testing] [completed|draft]
# Defaults: closed-testing, completed. While the app is still a draft in Play Console, Google only accepts `draft`.
# Open testing and production are deliberately not possible from here: start those by hand on GitHub.
set -euo pipefail

track="${1:-closed-testing}"
status="${2:-completed}"
case "$track" in
  skip | internal | closed-testing) ;;
  *)
    echo "Unknown or not allowed track '$track'. Use: skip, internal or closed-testing." >&2
    exit 1
    ;;
esac

case "$status" in
  completed | draft) ;;
  *)
    echo "Unknown status '$status'. Use: completed or draft." >&2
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

# Changes reach develop only through a pull request, so there is nothing to push here: refuse instead of pushing.
git fetch -q origin develop
ahead="$(git rev-list --count origin/develop..develop)"
behind="$(git rev-list --count develop..origin/develop)"
if [ "$ahead" != "0" ]; then
  echo "Local develop has $ahead commit(s) that are not on GitHub. Changes reach develop through a pull request, so open one." >&2
  exit 1
fi
if [ "$behind" != "0" ]; then
  echo "Local develop is $behind commit(s) behind GitHub. Run: git pull --ff-only origin develop" >&2
  exit 1
fi
gh workflow run android-release.yml --ref develop \
  -f deploy_to_play="$track" -f run_checks=true -f release_status="$status"
sleep 5
echo "Started the release for '$track' (status: $status). Latest run:"
gh run list --workflow android-release.yml --limit 1
