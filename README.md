# Miro Skill for OpenClaw

> **The Miro skill is retired.** It won't get new features, bug fixes or security updates, and anything described below as planned won't be built. The code stays here under the MIT license.
>
> If you stop using it, delete the Miro access token you saved for it, then revoke it in your Miro app settings.

OpenClaw skill for Miro REST API - manage boards, create diagrams, and automate whiteboard workflows.

## Features

- 🎨 **Board Management** - Create, list, and manage Miro boards
- 📝 **Content Creation** - Add sticky notes, shapes, connectors, and more
- 📤 **Export** - Download boards as PNG or PDF
- 🤖 **AI Workflows** - Generate diagrams from PRDs, code, or text (coming soon)

## Quick Start

1. **Get your Miro access token:**
   - Go to https://miro.com/app/settings/user-profile/apps
   - Create a new app
   - Generate an access token

2. **Set environment variable:**
   ```bash
   export MIRO_ACCESS_TOKEN="your-token-here"
   ```

3. **List your boards:**
   ```bash
   ./scripts/boards.sh list
   ```

4. **Create a new board:**
   ```bash
   ./scripts/boards.sh create "My Project Board"
   ```

## Installation

### Via ClawHub (Recommended)

```bash
clawhub install miro-api
```

### Manual Installation

```bash
git clone https://github.com/chrisagiddings/openclaw-miro-skill.git
cd openclaw-miro-skill
chmod +x scripts/*.sh
```

## Usage Examples

### List Boards
```bash
./scripts/boards.sh list
./scripts/boards.sh list --limit 50
./scripts/boards.sh list --query "Sprint Planning"
```

### Create Board with Content
```bash
# Create board
BOARD_ID=$(./scripts/boards.sh create "Team Retro" | jq -r '.id')

# Add sticky notes
./scripts/items.sh sticky-note "$BOARD_ID" "What went well?" --color green --x -300 --y 0
./scripts/items.sh sticky-note "$BOARD_ID" "What didn't?" --color red --x 0 --y 0
./scripts/items.sh sticky-note "$BOARD_ID" "Action items" --color yellow --x 300 --y 0

echo "Board created: https://miro.com/app/board/$BOARD_ID"
```

### Export Board
```bash
./scripts/export.sh png $BOARD_ID board.png
./scripts/export.sh pdf $BOARD_ID board.pdf
```

## Documentation

See [SKILL.md](SKILL.md) for full documentation including:
- Setup instructions
- API reference
- Common patterns
- Security best practices
- Error handling

## Requirements

- `curl` - HTTP client
- `jq` - JSON processor
- Miro account with API access

## Security

- Never commit your access token
- Use environment variables for credentials
- Store tokens in 1Password CLI for production
- Review [Security Notes](SKILL.md#security-notes) in SKILL.md

## API Reference

This skill uses the [Miro REST API v2](https://developers.miro.com/docs/rest-api-reference).

**Rate Limits:**
- 100 requests per minute per token
- 1000 requests per hour per token

## Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## Related Projects

- [Miro MCP Server](https://developers.miro.com/docs/miro-mcp) - Official MCP implementation
- [OpenClaw](https://github.com/openclaw/openclaw) - AI assistant platform

## License

MIT License - see [LICENSE](LICENSE)

## Support

- **Issues:** https://github.com/chrisagiddings/openclaw-miro-skill/issues
- **Miro API Docs:** https://developers.miro.com/docs
- **OpenClaw Docs:** https://docs.openclaw.ai

---

Made with ❤️ for the OpenClaw community
