# Miro Skill Setup Guide

## Quick Start (5 minutes)

### 1. Get Your Access Token

1. Visit https://miro.com/app/settings/user-profile/apps
2. Click **"Create new app"**
3. App name: `OpenClaw Integration`
4. Click **"Create app"**
5. In the app settings, find **"Your access token"**
6. Click **"Generate new token"**
7. Copy the token (format: `your-token-here`)

### 2. Set Environment Variable

```bash
export MIRO_ACCESS_TOKEN="your-token-here"
```

**Make it permanent** (add to `~/.zshrc` or `~/.bashrc`):
```bash
echo 'export MIRO_ACCESS_TOKEN="your-token-here"' >> ~/.zshrc
source ~/.zshrc
```

### 3. Test Authentication

```bash
./scripts/auth.sh
```

You should see:
```
✓ MIRO_ACCESS_TOKEN is set
✓ Token is valid
User: Your Name
Team: Your Team
Scopes: boards:read, boards:write, ...
```

### 4. Try It Out

```bash
# List your boards
./scripts/boards.sh list

# Create a test board
./scripts/boards.sh create "OpenClaw Test Board"

# Get board details (use ID from previous command)
./scripts/boards.sh get uXjVKbxSBQo=

# Create a sticky note
BOARD_ID="uXjVKbxSBQo="  # Replace with your board ID
./scripts/items.sh sticky-note "$BOARD_ID" "Hello from OpenClaw!"

# List board items
./scripts/items.sh list "$BOARD_ID"
```

## Required Scopes

The access token must have these scopes:
- `boards:read` - Read board data
- `boards:write` - Create and modify boards
- `team:read` - Access team information (optional)

Scopes are set when creating your app. Default tokens include all necessary scopes.

## OAuth Setup (Production)

For production apps or team-wide deployment:

### 1. Configure OAuth

1. Go to your app settings
2. Set **Redirect URI**: `http://localhost:8080/callback`
3. Note your **Client ID** and **Client Secret**

### 2. Set OAuth Variables

```bash
export MIRO_CLIENT_ID="your-client-id"
export MIRO_CLIENT_SECRET="your-client-secret"
```

### 3. Implement Authorization Flow

The OAuth 2.0 flow is:
1. Redirect user to Miro authorization URL
2. User approves scopes
3. Miro redirects to your callback with auth code
4. Exchange auth code for access token
5. Store and use access token

See: https://developers.miro.com/docs/getting-started-with-oauth

## Security Best Practices

### 1. Use 1Password CLI (Recommended)

```bash
# Store token in 1Password
op item create --category=API_CREDENTIAL \
  --title="Miro Access Token" \
  access_token[password]="your-token-here"

# Use in scripts
export MIRO_ACCESS_TOKEN=$(op read "op://Private/Miro Access Token/access_token")
```

### 2. Never Commit Tokens

```bash
# Add to .gitignore
echo ".env" >> .gitignore
echo "*.token" >> .gitignore
```

### 3. Rotate Tokens Regularly

- Regenerate tokens every 90 days
- Revoke old tokens after rotation
- Use expiring tokens for production (60-day refresh cycle)

## Troubleshooting

### "401 Unauthorized"

```bash
# Token is invalid or expired
# Solution: Generate new token and update env var
export MIRO_ACCESS_TOKEN="new-token-here"
```

### "403 Forbidden"

```bash
# Token doesn't have required scopes
# Solution: Check scopes in app settings
./scripts/auth.sh  # Shows current scopes
```

### "404 Not Found"

```bash
# Board or item doesn't exist
# Solution: Verify IDs
./scripts/boards.sh list  # Get valid board IDs
```

### "429 Rate Limited"

```bash
# Too many requests
# Solution: Add delays between calls
sleep 1  # Wait 1 second between operations
```

**Rate Limits:**
- 100 requests/minute per token
- 1000 requests/hour per token

## Testing

### Manual Test Suite

```bash
#!/bin/bash
# test.sh - Quick validation

set -e

echo "Testing authentication..."
./scripts/auth.sh

echo "Testing board creation..."
BOARD=$(./scripts/boards.sh create "Test Board $(date +%s)" | jq -r '.id')
echo "Created board: $BOARD"

echo "Testing sticky note creation..."
NOTE=$(./scripts/items.sh sticky-note "$BOARD" "Test Note" --color yellow | jq -r '.id')
echo "Created note: $NOTE"

echo "Testing shape creation..."
SHAPE=$(./scripts/items.sh shape "$BOARD" "Test Shape" --shape rectangle | jq -r '.id')
echo "Created shape: $SHAPE"

echo "Testing connector creation..."
./scripts/items.sh connector "$BOARD" "$NOTE" "$SHAPE"
echo "Created connector"

echo "Testing board list..."
./scripts/items.sh list "$BOARD"

echo "All tests passed! ✓"
```

## Next Steps

1. **Test the scripts** with your access token
2. **Report issues** at https://github.com/chrisagiddings/openclaw-miro-skill/issues
3. **Read API docs** at https://developers.miro.com/docs
4. **Explore examples** in the repository

## Getting Help

- **Miro API Docs**: https://developers.miro.com/docs
- **GitHub Issues**: https://github.com/chrisagiddings/openclaw-miro-skill/issues
- **OpenClaw Discord**: https://discord.com/invite/clawd
