#!/usr/bin/env bash
set -euo pipefail

# This environment checks out expo and some1sjourney-web beside this repo.
# Fail instead of skipping them, so a missing checkout cannot look successful.
if [ ! -d /agent/repos/expo ] || [ ! -d /agent/repos/some1sjourney-web ]; then
  echo "Expected /agent/repos/expo and /agent/repos/some1sjourney-web to be checked out." >&2
  exit 1
fi

# npm ci fails on the committed Expo and web lockfiles with the image npm.
# --no-package-lock installs without rewriting those committed lockfiles.
cd /agent/repos/expo
npm install --no-audit --no-fund --no-package-lock
npm ci --prefix server --no-audit --no-fund
# Integration tests need a Windows-only embedded Postgres binary.
# --force lets the Linux image install the unit-test dependencies.
npm install --prefix tests --ignore-scripts --no-audit --no-fund --force --no-package-lock

cd /agent/repos/some1sjourney-web
npm install --no-audit --no-fund --no-package-lock
