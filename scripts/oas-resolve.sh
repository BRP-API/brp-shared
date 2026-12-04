#!/usr/bin/env bash
#
# Werkt vanuit elke map, ook vanuit de terminal van een IDE: ga eerst naar de
# root van de repository (de map boven scripts/). $0 is het pad van dit script.
# Windows: draai met Git Bash.
cd "$(dirname "$0")/.." || exit 1

npx --ignore-scripts redocly bundle ./specificatie/referentie-data-api/openapi.yaml -o ./specificatie/referentie-data-api/resolved/openapi.yaml
npx --ignore-scripts redocly bundle ./specificatie/referentie-gezag-api/openapi.yaml -o ./specificatie/referentie-gezag-api/resolved/openapi.yaml
npx --ignore-scripts redocly bundle ./specificatie/referentie-gezag-api/openapi-v2.yaml -o ./specificatie/referentie-gezag-api/resolved/openapi-v2.yaml
npx --ignore-scripts redocly bundle ./specificatie/referentie-informatie-api/openapi.yaml -o ./specificatie/referentie-informatie-api/resolved/openapi.yaml
