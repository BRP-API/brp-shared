#!/usr/bin/env bash
#
# Werkt vanuit elke map, ook vanuit de terminal van een IDE: ga eerst naar de
# root van de repository (de map boven scripts/). $0 is het pad van dit script.
# Windows: draai met Git Bash.
cd "$(dirname "$0")/.." || exit 1

# --profile tools zodat pgadmin ook wordt gestopt wanneer deze lokaal is gestart
docker compose \
    -f .docker/db.yml \
    --profile tools \
    down
