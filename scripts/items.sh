#!/bin/bash
# Miro Board Items Management

set -euo pipefail

BASE_URL="https://api.miro.com/v2"
TOKEN="${MIRO_ACCESS_TOKEN:-}"

if [ -z "$TOKEN" ]; then
  echo "Error: MIRO_ACCESS_TOKEN not set" >&2
  exit 1
fi

list_items() {
  local board_id="$1"
  local type="${2:-}"
  local limit="${3:-50}"
  
  local url="$BASE_URL/boards/$board_id/items?limit=$limit"
  
  if [ -n "$type" ]; then
    url="$url&type=$type"
  fi
  
  RESPONSE=$(curl -s -w "\n%{http_code}" \
    -H "Authorization: Bearer $TOKEN" "$url")
  
  STATUS=$(echo "$RESPONSE" | tail -n1)
  BODY=$(echo "$RESPONSE" | sed '$d')
  
  if [ "$STATUS" = "200" ]; then
    echo "$BODY" | jq '.'
  else
    echo "Error: HTTP $STATUS" >&2
    echo "$BODY" | jq '.' >&2
    return 1
  fi
}

create_sticky_note() {
  local board_id="$1"
  local content="$2"
  local color="${3:-light_yellow}"
  local x="${4:-0}"
  local y="${5:-0}"
  
  # Map common color names to Miro's color codes
  case "$color" in
    yellow) color="light_yellow" ;;
    red) color="red" ;;
    green) color="green" ;;
    blue) color="blue" ;;
    orange) color="orange" ;;
    pink) color="light_pink" ;;
    purple) color="violet" ;;
    gray|grey) color="gray" ;;
  esac
  
  local payload=$(jq -n \
    --arg content "$content" \
    --arg color "$color" \
    --arg x "$x" \
    --arg y "$y" \
    '{
      data: {
        content: $content,
        shape: "square"
      },
      style: {
        fillColor: $color
      },
      position: {
        x: ($x | tonumber),
        y: ($y | tonumber)
      },
      geometry: {
        width: 200,
        height: 200
      }
    }')
  
  RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "$payload" \
    "$BASE_URL/boards/$board_id/sticky_notes")
  
  STATUS=$(echo "$RESPONSE" | tail -n1)
  BODY=$(echo "$RESPONSE" | sed '$d')
  
  if [ "$STATUS" = "201" ] || [ "$STATUS" = "200" ]; then
    echo "$BODY" | jq '.'
  else
    echo "Error: HTTP $STATUS" >&2
    echo "$BODY" | jq '.' >&2
    return 1
  fi
}

create_shape() {
  local board_id="$1"
  local content="$2"
  local shape="${3:-rectangle}"
  local color="${4:-blue}"
  local x="${5:-0}"
  local y="${6:-0}"
  
  # Map color names
  case "$color" in
    yellow) color="light_yellow" ;;
    red) color="red" ;;
    green) color="green" ;;
    blue) color="blue" ;;
    orange) color="orange" ;;
    pink) color="light_pink" ;;
    purple) color="violet" ;;
    gray|grey) color="gray" ;;
  esac
  
  local payload=$(jq -n \
    --arg content "$content" \
    --arg shape "$shape" \
    --arg color "$color" \
    --arg x "$x" \
    --arg y "$y" \
    '{
      data: {
        content: $content,
        shape: $shape
      },
      style: {
        fillColor: $color
      },
      position: {
        x: ($x | tonumber),
        y: ($y | tonumber)
      },
      geometry: {
        width: 300,
        height: 150
      }
    }')
  
  RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "$payload" \
    "$BASE_URL/boards/$board_id/shapes")
  
  STATUS=$(echo "$RESPONSE" | tail -n1)
  BODY=$(echo "$RESPONSE" | sed '$d')
  
  if [ "$STATUS" = "201" ] || [ "$STATUS" = "200" ]; then
    echo "$BODY" | jq '.'
  else
    echo "Error: HTTP $STATUS" >&2
    echo "$BODY" | jq '.' >&2
    return 1
  fi
}

create_connector() {
  local board_id="$1"
  local start_id="$2"
  local end_id="$3"
  local style="${4:-curved}"
  local color="${5:-black}"
  
  local payload=$(jq -n \
    --arg start "$start_id" \
    --arg end "$end_id" \
    --arg style "$style" \
    --arg color "$color" \
    '{
      startItem: {id: $start},
      endItem: {id: $end},
      style: {
        strokeStyle: $style,
        strokeColor: $color,
        strokeWidth: "2"
      },
      shape: $style
    }')
  
  RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "$payload" \
    "$BASE_URL/boards/$board_id/connectors")
  
  STATUS=$(echo "$RESPONSE" | tail -n1)
  BODY=$(echo "$RESPONSE" | sed '$d')
  
  if [ "$STATUS" = "201" ] || [ "$STATUS" = "200" ]; then
    echo "$BODY" | jq '.'
  else
    echo "Error: HTTP $STATUS" >&2
    echo "$BODY" | jq '.' >&2
    return 1
  fi
}

usage() {
  cat <<EOF
Usage: items.sh <command> <board-id> [options]

Commands:
  list <board-id> [--type TYPE]                    List board items
  sticky-note <board-id> <text> [OPTIONS]         Create sticky note
  shape <board-id> <text> [OPTIONS]                Create shape
  connector <board-id> <start-id> <end-id> [OPT]  Create connector

Sticky Note Options:
  --color COLOR     yellow, red, green, blue, etc. (default: yellow)
  --x X             X coordinate (default: 0)
  --y Y             Y coordinate (default: 0)

Shape Options:
  --shape SHAPE     rectangle, circle, diamond, triangle (default: rectangle)
  --color COLOR     Color name (default: blue)
  --x X             X coordinate (default: 0)
  --y Y             Y coordinate (default: 0)

Connector Options:
  --style STYLE     normal, curved, elbowed (default: normal)
  --color COLOR     Color name (default: black)

Examples:
  items.sh list o9J_k1...
  items.sh list o9J_k1... --type sticky_note
  items.sh sticky-note o9J_k1... "Important note"
  items.sh sticky-note o9J_k1... "Bug fix" --color red --x 100 --y 200
  items.sh shape o9J_k1... "Process" --shape rectangle --color blue
  items.sh connector o9J_k1... item-1 item-2 --style curved
EOF
}

# Parse command
COMMAND="${1:-}"
shift || true

case "$COMMAND" in
  list)
    BOARD_ID="${1:-}"
    shift || true
    
    if [ -z "$BOARD_ID" ]; then
      echo "Error: Board ID required" >&2
      usage
      exit 1
    fi
    
    TYPE=""
    
    while [[ $# -gt 0 ]]; do
      case "$1" in
        --type)
          TYPE="$2"
          shift 2
          ;;
        *)
          echo "Unknown option: $1" >&2
          usage
          exit 1
          ;;
      esac
    done
    
    list_items "$BOARD_ID" "$TYPE"
    ;;
    
  sticky-note)
    BOARD_ID="${1:-}"
    CONTENT="${2:-}"
    shift 2 || true
    
    if [ -z "$BOARD_ID" ] || [ -z "$CONTENT" ]; then
      echo "Error: Board ID and content required" >&2
      usage
      exit 1
    fi
    
    COLOR="yellow"
    X="0"
    Y="0"
    
    while [[ $# -gt 0 ]]; do
      case "$1" in
        --color)
          COLOR="$2"
          shift 2
          ;;
        --x)
          X="$2"
          shift 2
          ;;
        --y)
          Y="$2"
          shift 2
          ;;
        *)
          echo "Unknown option: $1" >&2
          usage
          exit 1
          ;;
      esac
    done
    
    create_sticky_note "$BOARD_ID" "$CONTENT" "$COLOR" "$X" "$Y"
    ;;
    
  shape)
    BOARD_ID="${1:-}"
    CONTENT="${2:-}"
    shift 2 || true
    
    if [ -z "$BOARD_ID" ] || [ -z "$CONTENT" ]; then
      echo "Error: Board ID and content required" >&2
      usage
      exit 1
    fi
    
    SHAPE="rectangle"
    COLOR="blue"
    X="0"
    Y="0"
    
    while [[ $# -gt 0 ]]; do
      case "$1" in
        --shape)
          SHAPE="$2"
          shift 2
          ;;
        --color)
          COLOR="$2"
          shift 2
          ;;
        --x)
          X="$2"
          shift 2
          ;;
        --y)
          Y="$2"
          shift 2
          ;;
        *)
          echo "Unknown option: $1" >&2
          usage
          exit 1
          ;;
      esac
    done
    
    create_shape "$BOARD_ID" "$CONTENT" "$SHAPE" "$COLOR" "$X" "$Y"
    ;;
    
  connector)
    BOARD_ID="${1:-}"
    START_ID="${2:-}"
    END_ID="${3:-}"
    shift 3 || true
    
    if [ -z "$BOARD_ID" ] || [ -z "$START_ID" ] || [ -z "$END_ID" ]; then
      echo "Error: Board ID, start ID, and end ID required" >&2
      usage
      exit 1
    fi
    
    STYLE="normal"
    COLOR="black"
    
    while [[ $# -gt 0 ]]; do
      case "$1" in
        --style)
          STYLE="$2"
          shift 2
          ;;
        --color)
          COLOR="$2"
          shift 2
          ;;
        *)
          echo "Unknown option: $1" >&2
          usage
          exit 1
          ;;
      esac
    done
    
    create_connector "$BOARD_ID" "$START_ID" "$END_ID" "$STYLE" "$COLOR"
    ;;
    
  *)
    usage
    exit 1
    ;;
esac
