#!/usr/bin/env bash
#
# Werkt vanuit elke map, ook vanuit de terminal van een IDE: ga eerst naar de
# root van de repository (de map boven scripts/). $0 is het pad van dit script.
# Windows: draai met Git Bash.
cd "$(dirname "$0")/.." || exit 1

MODE=$1

# pgadmin (profile 'tools') alleen lokaal starten, niet in de CI
if [[ "$MODE" = "ci" ]]; then PROFILE_ARGS=(); else PROFILE_ARGS=(--profile tools); fi

docker compose \
    -f .docker/db.yml \
    "${PROFILE_ARGS[@]}" \
    up -d
