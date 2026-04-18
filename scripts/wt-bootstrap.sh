#!/usr/bin/env bash
#
# Bootstrap a fresh Conductor AI Workspace (git worktree):
#   - install deps if missing
#   - pick the next free port from $BASE_PORT upward
#   - launch `pnpm dev` in the background, detached from this shell
#   - persist pid/port/url under .wt/ so wt-shutdown.sh can reverse it
#
# Exits immediately after launching so it composes with `<script> && claude`.

set -euo pipefail

BASE_PORT="${BASE_PORT:-3000}"
MAX_PORT="${MAX_PORT:-3100}"

ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"

STATE_DIR="$ROOT/.wt"
mkdir -p "$STATE_DIR"

if [[ ! -d node_modules ]]; then
  echo "[wt-bootstrap] installing deps..."
  pnpm install --prefer-offline
fi

port=$BASE_PORT
while (( port <= MAX_PORT )); do
  if ! lsof -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
    break
  fi
  port=$((port + 1))
done

if (( port > MAX_PORT )); then
  echo "[wt-bootstrap] no free port in $BASE_PORT..$MAX_PORT" >&2
  exit 1
fi

echo "$port" > "$STATE_DIR/port"
echo "http://localhost:$port" > "$STATE_DIR/url"

export PORT="$port"
export NODE_ENV=development
export NEXT_TELEMETRY_DISABLED=1
export NEXT_PUBLIC_WORKSPACE="$(basename "$ROOT")"

: > "$STATE_DIR/dev.log"
nohup pnpm dev >>"$STATE_DIR/dev.log" 2>&1 &
pid=$!
echo "$pid" > "$STATE_DIR/pid"
disown "$pid" 2>/dev/null || true

echo "[wt-bootstrap] $(basename "$ROOT") -> http://localhost:$port (pid $pid)"
echo "[wt-bootstrap] logs: $STATE_DIR/dev.log"
