#!/usr/bin/env bash
set -euo pipefail

echo "=== Host identity ==="
hostname
hostname -I

if [[ "${1:-}" == "app-a" ]]; then
  TARGET="10.20.1.10"
elif [[ "${1:-}" == "app-b" ]]; then
  TARGET="10.10.2.10"
else
  echo "Usage: $0 app-a|app-b"
  exit 2
fi

echo "=== Private connectivity test to ${TARGET} ==="
ping -c 4 "$TARGET"
