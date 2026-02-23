#!/bin/bash
# Miro Board Export

set -euo pipefail

BASE_URL="https://api.miro.com/v2"
TOKEN="${MIRO_ACCESS_TOKEN:-}"

if [ -z "$TOKEN" ]; then
  echo "Error: MIRO_ACCESS_TOKEN not set" >&2
  exit 1
fi

export_board() {
  local format="$1"
  local board_id="$2"
  local output="$3"
  
  # Request export
  local payload=$(jq -n --arg format "$format" '{format: $format}')
  
  local export_response=$(curl -s -X POST \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "$payload" \
    "$BASE_URL/boards/$board_id/export")
  
  local export_url=$(echo "$export_response" | jq -r '.url // empty')
  
  if [ -z "$export_url" ]; then
    echo "Error: Export failed" >&2
    echo "$export_response" | jq '.' >&2
    exit 1
  fi
  
  # Download file
  echo "Exporting board to $output..." >&2
  curl -s -L "$export_url" -o "$output"
  echo "Export complete: $output" >&2
}

usage() {
  cat <<EOF
Usage: export.sh <format> <board-id> <output-file>

Formats:
  png      Export as PNG image
  pdf      Export as PDF document

Examples:
  export.sh png o9J_k1... board.png
  export.sh pdf o9J_k1... board.pdf
EOF
}

# Parse arguments
FORMAT="${1:-}"
BOARD_ID="${2:-}"
OUTPUT="${3:-}"

if [ -z "$FORMAT" ] || [ -z "$BOARD_ID" ] || [ -z "$OUTPUT" ]; then
  usage
  exit 1
fi

case "$FORMAT" in
  png|pdf)
    export_board "$FORMAT" "$BOARD_ID" "$OUTPUT"
    ;;
  *)
    echo "Error: Invalid format '$FORMAT'" >&2
    usage
    exit 1
    ;;
esac
