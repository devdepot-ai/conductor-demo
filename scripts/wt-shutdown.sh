#!/usr/bin/env bash
#
# Tear down the dev server started by wt-bootstrap.sh for this worktree.
# Kills the pid recorded in .wt/pid, then sweeps anything still listening
# on .wt/port, then clears the state dir.

set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)"
STATE_DIR="$ROOT/.wt"

if [[ ! -d "$STATE_DIR" ]]; then
  echo "[wt-shutdown] nothing to stop (no .wt/ state)"
  exit 0
fi

stop_pid() {
  local pid="$1"
  [[ -z "$pid" ]] && return 0
  kill -0 "$pid" 2>/dev/null || return 0
  kill -TERM "$pid" 2>/dev/null || true
  for _ in 1 2 3 4 5; do
    kill -0 "$pid" 2>/dev/null || return 0
    sleep 1
  done
  kill -KILL "$pid" 2>/dev/null || true
}

if [[ -f "$STATE_DIR/pid" ]]; then
  pid="$(cat "$STATE_DIR/pid")"
  # Kill the whole process group — Next dev spawns children.
  pgid="$(ps -o pgid= -p "$pid" 2>/dev/null | tr -d ' ' || true)"
  if [[ -n "${pgid:-}" ]]; then
    kill -TERM -"$pgid" 2>/dev/null || true
    sleep 1
    kill -KILL -"$pgid" 2>/dev/null || true
  else
    stop_pid "$pid"
  fi
fi

if [[ -f "$STATE_DIR/port" ]]; then
  port="$(cat "$STATE_DIR/port")"
  stragglers="$(lsof -tiTCP:"$port" -sTCP:LISTEN 2>/dev/null || true)"
  if [[ -n "$stragglers" ]]; then
    # shellcheck disable=SC2086
    kill -TERM $stragglers 2>/dev/null || true
    sleep 1
    # shellcheck disable=SC2086
    kill -KILL $stragglers 2>/dev/null || true
  fi
  echo "[wt-shutdown] stopped dev server on port $port"
fi

rm -rf "$STATE_DIR"
