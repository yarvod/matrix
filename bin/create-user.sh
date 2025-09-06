#!/usr/bin/env bash
set -euo pipefail

# Create a Matrix user via Synapse utility inside the running container.
# Usage examples:
#   ./bin/create-user.sh alice            # normal user (prompts for password)
#   ./bin/create-user.sh admin --admin    # admin user

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <username> [--admin]"
  exit 1
fi

USERNAME="$1"; shift || true

docker exec -it matrix-synapse \
  register_new_matrix_user -c /data/homeserver.yaml "$@" \
  http://localhost:8008 -u "$USERNAME"

