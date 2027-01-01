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
export OPENCODE_CONFIG="${OPENCODE_CONFIG:-$ROOT_DIR/config/opencode.json}"
export OPENCODE_ALLOW_ALL_MODELS="${OPENCODE_ALLOW_ALL_MODELS:-true}"
export PATH="$ROOT_DIR/node_modules/.bin:$HOME/Github/narayam-memory/target/release:$HOME/.gemini/antigravity-cli/bin:$HOME/.local/bin:$PATH"

FORK_DIR="${NARAYAM_DIR:-${PAPERCLIP_FORK_DIR:-$HOME/Github/narayam}}"
if [[ -f "$FORK_DIR/server/node_modules/tsx/dist/cli.mjs" && -f "$FORK_DIR/cli/src/index.ts" ]]; then
  export PAPERCLIP_UI_DEV_MIDDLEWARE="${PAPERCLIP_UI_DEV_MIDDLEWARE:-false}"
  exec node "$FORK_DIR/server/node_modules/tsx/dist/cli.mjs" "$FORK_DIR/cli/src/index.ts" "$@"
fi

exec "$ROOT_DIR/node_modules/.bin/paperclipai" "$@"
