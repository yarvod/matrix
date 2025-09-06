#!/usr/bin/env bash
set -euo pipefail

# Helper to generate Synapse config into ./data/synapse using docker image
# Usage: SERVER_NAME=matrix.example.com ./bin/gen-config.sh

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"
cd "$ROOT_DIR"

if [[ -f .env ]]; then
  # shellcheck disable=SC2046
  export $(grep -v '^#' .env | xargs) || true
fi

if [[ -z "${SERVER_NAME:-}" ]]; then
  echo "ERROR: SERVER_NAME не задан. Укажите в .env или передайте SERVER_NAME=..."
  exit 1
fi

mkdir -p data/synapse

docker run --rm -it \
  -e SYNAPSE_SERVER_NAME="$SERVER_NAME" \
  -e SYNAPSE_REPORT_STATS=yes \
  -v "$PWD/data/synapse:/data" \
  matrixdotorg/synapse:latest generate

echo "\nГотово. Отредактируйте файл: data/synapse/homeserver.yaml (см. README)."

