#!/usr/bin/env bash
set -euo pipefail

# npm ci fails on the committed Expo and web lockfiles with the image npm,
# so install resolves from those lockfiles without rewriting the repository.
if [ -d /agent/repos/expo ]; then
  cd /agent/repos/expo
  npm install --no-audit --no-fund
  npm ci --prefix server --no-audit --no-fund
  # Integration tests need a Windows-only embedded Postgres binary.
  # --force lets the Linux image install the unit-test dependencies.
  npm install --prefix tests --ignore-scripts --no-audit --no-fund --force
fi

if [ -d /agent/repos/some1sjourney-web ]; then
  cd /agent/repos/some1sjourney-web
  npm install --no-audit --no-fund
fi
