#!/bin/bash
# Miro Boards Management

set -euo pipefail

BASE_URL="https://api.miro.com/v2"
TOKEN="${MIRO_ACCESS_TOKEN:-}"

if [ -z "$TOKEN" ]; then
  echo "Error: MIRO_ACCESS_TOKEN not set" >&2
  exit 1
fi

list_boards() {
  local limit="${1:-20}"
  local query="${2:-}"
  local sort="${3:-default}"
  
  local url="$BASE_URL/boards?limit=$limit"
  
  if [ -n "$query" ]; then
    url="$url&query=$(printf '%s' "$query" | jq -sRr @uri)"
  fi
  
  if [ "$sort" != "default" ]; then
    url="$url&sort=$sort"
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

create_board() {
  local name="$1"
  local description="${2:-}"
  local policy="${3:-private}"
  
  local payload=$(jq -n \
    --arg name "$name" \
    --arg desc "$description" \
    --arg policy "$policy" \
    '{
      name: $name,
      description: $desc,
      policy: {
        permissionsPolicy: {
          collaborationToolsStartAccess: "all_editors",
          copyAccess: "team_members_with_editing_rights",
          sharingAccess: "team_members_with_editing_rights"
        },
        sharingPolicy: {
          access: $policy,
          teamAccess: "edit"
        }
      }
    }')
  
  RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
    -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d "$payload" \
    "$BASE_URL/boards")
  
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

get_board() {
  local board_id="$1"
  
  RESPONSE=$(curl -s -w "\n%{http_code}" \
    -H "Authorization: Bearer $TOKEN" \
    "$BASE_URL/boards/$board_id")
  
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

delete_board() {
  local board_id="$1"
  
  RESPONSE=$(curl -s -w "\n%{http_code}" -X DELETE \
    -H "Authorization: Bearer $TOKEN" \
    "$BASE_URL/boards/$board_id")
  
  STATUS=$(echo "$RESPONSE" | tail -n1)
  
  if [ "$STATUS" = "204" ] || [ "$STATUS" = "200" ]; then
    echo "Board $board_id deleted successfully"
  else
    BODY=$(echo "$RESPONSE" | sed '$d')
    echo "Error: HTTP $STATUS" >&2
    echo "$BODY" | jq '.' >&2
    return 1
  fi
}

usage() {
  cat <<EOF
Usage: boards.sh <command> [options]

Commands:
  list [--limit N] [--query TEXT]     List boards
  create <name> [--description TEXT]  Create new board
  get <board-id>                       Get board details
  delete <board-id>                    Delete board

Examples:
  boards.sh list
  boards.sh list --limit 50 --query "Sprint"
  boards.sh create "My Board"
  boards.sh create "Roadmap" --description "Q1 2026 Roadmap"
  boards.sh get o9J_k1...
  boards.sh delete o9J_k1...
EOF
}

# Parse command
COMMAND="${1:-}"
shift || true

case "$COMMAND" in
  list)
    LIMIT=20
    QUERY=""
    
    while [[ $# -gt 0 ]]; do
      case "$1" in
        --limit)
          LIMIT="$2"
          shift 2
          ;;
        --query)
          QUERY="$2"
          shift 2
          ;;
        *)
          echo "Unknown option: $1" >&2
          usage
          exit 1
          ;;
      esac
    done
    
    list_boards "$LIMIT" "$QUERY"
    ;;
    
  create)
    NAME="${1:-}"
    DESCRIPTION=""
    shift || true
    
    if [ -z "$NAME" ]; then
      echo "Error: Board name required" >&2
      usage
      exit 1
    fi
    
    while [[ $# -gt 0 ]]; do
      case "$1" in
        --description)
          DESCRIPTION="$2"
          shift 2
          ;;
        *)
          echo "Unknown option: $1" >&2
          usage
          exit 1
          ;;
      esac
    done
    
    create_board "$NAME" "$DESCRIPTION"
    ;;
    
  get)
    BOARD_ID="${1:-}"
    
    if [ -z "$BOARD_ID" ]; then
      echo "Error: Board ID required" >&2
      usage
      exit 1
    fi
    
    get_board "$BOARD_ID"
    ;;
    
  delete)
    BOARD_ID="${1:-}"
    
    if [ -z "$BOARD_ID" ]; then
      echo "Error: Board ID required" >&2
      usage
      exit 1
    fi
    
    read -p "Are you sure you want to delete board $BOARD_ID? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
      delete_board "$BOARD_ID"
    else
      echo "Cancelled"
    fi
    ;;
    
  *)
    usage
    exit 1
    ;;
esac
