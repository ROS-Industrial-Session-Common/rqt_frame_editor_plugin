#!/bin/sh
# Run from this script's directory so Compose finds compose.yaml.
cd "$(dirname "$0")" || exit 1

# Match the container user's IDs to the user running this script.
export USERNAME="$(id -un)" USER_UID="$(id -u)" USER_GID="$(id -g)"

# Start container and wait for Terminator to close, then remove the container and network.
docker compose up --build && docker compose down
