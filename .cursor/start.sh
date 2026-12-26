#!/usr/bin/env bash
set -euo pipefail

if [ ! -d /agent/repos/expo ] || [ ! -d /agent/repos/some1sjourney-web ]; then
  echo "Expected /agent/repos/expo and /agent/repos/some1sjourney-web to be checked out." >&2
  exit 1
fi

start_session() {
  local name="$1"
  local cmd="$2"
  if tmux has-session -t "=$name" 2>/dev/null; then
    return 0
  fi
  tmux new-session -d -s "$name" -c /agent -- bash -lc "$cmd"
}

start_session game-server 'cd /agent/repos/expo/server && PORT=3000 node server.js 2>&1 | tee /tmp/game-server.log'

# Webpack is required: the default Turbopack dev server fails to resolve next/font/google.
start_session web 'set -a; [ -f /agent/repos/expo/.env ] && source /agent/repos/expo/.env; set +a; export NEXT_PUBLIC_SUPABASE_URL="${EXPO_PUBLIC_SUPABASE_URL:-}"; export NEXT_PUBLIC_SUPABASE_ANON_KEY="${EXPO_PUBLIC_SUPABASE_ANON_KEY:-}"; cd /agent/repos/some1sjourney-web && npx next dev --webpack --hostname 0.0.0.0 --port 3001 2>&1 | tee /tmp/web.log'

# Do not set CI=1: Expo disables file watching and Fast Refresh in CI mode.
start_session expo-web 'cd /agent/repos/expo && BROWSER=none npx expo start --web --port 8081 2>&1 | tee /tmp/expo-web.log'
