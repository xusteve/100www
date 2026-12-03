#!/usr/bin/env bash
# Anonymous DNS lookup through the 100www REST API.
set -euo pipefail

DOMAIN="${1:-example.com}"

curl -sS "https://100www.dev/api/v1/tools/dns-lookup?d=${DOMAIN}&rec=A,AAAA,MX" \
  | python3 -m json.tool
