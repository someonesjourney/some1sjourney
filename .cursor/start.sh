#!/usr/bin/env bash
set -euo pipefail

start_session() {
  local name="$1"
  local cmd="$2"
  if tmux has-session -t "=$name" 2>/dev/null; then
    return 0
  fi
  tmux new-session -d -s "$name" -c /agent -- bash -lc "$cmd"
}

if [ -d /agent/repos/expo/server ]; then
  start_session game-server 'cd /agent/repos/expo/server && PORT=3000 node server.js 2>&1 | tee /tmp/game-server.log'
fi

if [ -d /agent/repos/some1sjourney-web ]; then
  # Webpack is required: the default Turbopack dev server fails to resolve next/font/google.
  start_session web 'set -a; [ -f /agent/repos/expo/.env ] && source /agent/repos/expo/.env; set +a; export NEXT_PUBLIC_SUPABASE_URL="${EXPO_PUBLIC_SUPABASE_URL:-}"; export NEXT_PUBLIC_SUPABASE_ANON_KEY="${EXPO_PUBLIC_SUPABASE_ANON_KEY:-}"; cd /agent/repos/some1sjourney-web && npx next dev --webpack --hostname 0.0.0.0 --port 3001 2>&1 | tee /tmp/web.log'
fi

if [ -d /agent/repos/expo ]; then
  start_session expo-web 'cd /agent/repos/expo && CI=1 npx expo start --web --port 8081 2>&1 | tee /tmp/expo-web.log'
fi
