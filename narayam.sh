#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load local .env if present
if [[ -f "$ROOT_DIR/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT_DIR/.env"
  set +a
fi

export PAPERCLIP_HOME="${PAPERCLIP_HOME:-$ROOT_DIR/data}"
export NARAYAM_MEMORY_DB="${NARAYAM_MEMORY_DB:-$ROOT_DIR/data/narayam-memory.db}"
export NARAYAM_MEMORY_PORT="${NARAYAM_MEMORY_PORT:-8787}"
export OPENCODE_CONFIG="${OPENCODE_CONFIG:-$ROOT_DIR/config/opencode.json}"
export OPENCODE_ALLOW_ALL_MODELS="${OPENCODE_ALLOW_ALL_MODELS:-true}"
export PATH="$ROOT_DIR/node_modules/.bin:$HOME/Github/narayam-memory/target/release:$HOME/.gemini/antigravity-cli/bin:$HOME/.local/bin:$PATH"

# Auto-start local Streamable HTTP MCP server (`http://127.0.0.1:8787/mcp`) when running `narayam run`
if [[ "${1:-}" == "run" ]] && command -v narayam-memory >/dev/null 2>&1; then
  if ! curl -fsS --max-time 1 "http://127.0.0.1:${NARAYAM_MEMORY_PORT}/health" >/dev/null 2>&1; then
    narayam-memory --db "$NARAYAM_MEMORY_DB" serve --host 127.0.0.1 --port "$NARAYAM_MEMORY_PORT" \
      >"$ROOT_DIR/data/narayam-memory.log" 2>&1 &
  fi
fi

FORK_DIR="${NARAYAM_DIR:-${PAPERCLIP_FORK_DIR:-$HOME/Github/narayam}}"
if [[ -f "$FORK_DIR/server/node_modules/tsx/dist/cli.mjs" && -f "$FORK_DIR/cli/src/index.ts" ]]; then
  export PAPERCLIP_UI_DEV_MIDDLEWARE="${PAPERCLIP_UI_DEV_MIDDLEWARE:-false}"
  export PAPERCLIP_BUNDLED_PLUGIN_ROOT="${PAPERCLIP_BUNDLED_PLUGIN_ROOT:-$FORK_DIR/packages/plugins}"
  exec node "$FORK_DIR/server/node_modules/tsx/dist/cli.mjs" "$FORK_DIR/cli/src/index.ts" "$@"
fi

exec "$ROOT_DIR/node_modules/.bin/paperclipai" "$@"
