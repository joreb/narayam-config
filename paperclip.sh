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
export OPENCODE_CONFIG="${OPENCODE_CONFIG:-$ROOT_DIR/config/opencode.json}"
export OPENCODE_ALLOW_ALL_MODELS="${OPENCODE_ALLOW_ALL_MODELS:-true}"
export PATH="$ROOT_DIR/node_modules/.bin:$HOME/.local/bin:$PATH"

exec "$ROOT_DIR/node_modules/.bin/paperclipai" "$@"
