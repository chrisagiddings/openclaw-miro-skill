#!/bin/bash
# Miro Authentication Helper

set -euo pipefail

usage() {
  cat <<EOF
Miro Authentication Setup

Step 1: Create a Miro App
   1. Go to https://miro.com/app/settings/user-profile/apps
   2. Click "Create new app"
   3. Name: "OpenClaw Integration"
   4. Copy your Client ID and Client Secret

Step 2: Get Access Token (Quick Start)
   1. In your app settings, go to "Your access token"
   2. Click "Generate new token"
   3. Copy the token (starts with "Bearer ...")
   4. Export it: export MIRO_ACCESS_TOKEN="your-token-here"

Step 3: (Optional) Full OAuth Flow
   For production apps, implement OAuth 2.0:
   - Set redirect URI: http://localhost:8080/callback
   - Follow OAuth 2.0 authorization code flow
   - See: https://developers.miro.com/docs/getting-started-with-oauth

Current Token Status:
EOF

  if [ -n "${MIRO_ACCESS_TOKEN:-}" ]; then
    echo "  ✓ MIRO_ACCESS_TOKEN is set"
    
    # Test the token
    RESPONSE=$(curl -s -w "\n%{http_code}" \
      -H "Authorization: Bearer $MIRO_ACCESS_TOKEN" \
      "https://api.miro.com/v1/oauth-token")
    
    STATUS=$(echo "$RESPONSE" | tail -n1)
    BODY=$(echo "$RESPONSE" | sed '$d')
    
    if [ "$STATUS" = "200" ]; then
      echo "  ✓ Token is valid"
      echo "$BODY" | jq -r '
        "  User: \(.user.name)",
        "  Team: \(.team.name)",
        "  Scopes: \(.scopes | join(", "))"
      ' 2>/dev/null || echo "  (Token info not available)"
    else
      echo "  ✗ Token is invalid or expired"
      echo "  Response: $BODY"
    fi
  else
    echo "  ✗ MIRO_ACCESS_TOKEN not set"
    echo ""
    echo "Set your token:"
    echo "  export MIRO_ACCESS_TOKEN=\"your-token-here\""
  fi
}

# Show usage
usage
