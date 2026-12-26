#!/usr/bin/env bash
set -euo pipefail

# This environment checks out expo and some1sjourney-web beside this repo.
# Fail instead of skipping them, so a missing checkout cannot look successful.
if [ ! -d /agent/repos/expo ] || [ ! -d /agent/repos/some1sjourney-web ]; then
  echo "Expected /agent/repos/expo and /agent/repos/some1sjourney-web to be checked out." >&2
  exit 1
fi

restore_lockfile() {
  local repo="$1"
  local lockfile="$2"
  if [ -f "$repo/$lockfile" ]; then
    git -C "$repo" checkout -- "$lockfile"
  fi
}

# npm ci fails because the committed Expo and web lockfiles are out of sync
# with package.json. npm install still reads those lockfiles. Restore them
# afterward so the environment build does not leave the checkouts dirty.
cd /agent/repos/expo
npm install --no-audit --no-fund
restore_lockfile /agent/repos/expo package-lock.json
npm ci --prefix server --no-audit --no-fund
restore_lockfile /agent/repos/expo server/package-lock.json
# Integration tests need a Windows-only embedded Postgres binary.
# --force lets the Linux image install the unit-test dependencies.
npm install --prefix tests --ignore-scripts --no-audit --no-fund --force
restore_lockfile /agent/repos/expo tests/package-lock.json

cd /agent/repos/some1sjourney-web
npm install --no-audit --no-fund
restore_lockfile /agent/repos/some1sjourney-web package-lock.json
