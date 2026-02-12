# Claude Code Config

Portable Claude Code (`~/.claude/`) configuration for syncing between machines.

## What's Here

| File | Purpose |
|------|---------|
| `settings.json` | Main config — permissions, env vars, spinner verbs, status line, teammate mode |
| `output-styles/pirate.md` | Custom output style: professional pirate with subtle nautical flavor |
| `status-line.sh` | Synthwave purple status bar — context window gauge, git info, line counts |
| `plugins/config.json` | Plugin repositories (currently empty) |
| `plugins/known_marketplaces.json` | Registered plugin marketplaces |

## Quick Install

```bash
# Clone
git clone git@github.com:ben4mn/claudecode.git /tmp/claudecode

# Copy files into place
mkdir -p ~/.claude/output-styles ~/.claude/plugins
cp /tmp/claudecode/settings.json ~/.claude/
cp /tmp/claudecode/output-styles/pirate.md ~/.claude/output-styles/
cp /tmp/claudecode/status-line.sh ~/.claude/
chmod +x ~/.claude/status-line.sh
cp /tmp/claudecode/plugins/config.json ~/.claude/plugins/
cp /tmp/claudecode/plugins/known_marketplaces.json ~/.claude/plugins/

# Cleanup
rm -rf /tmp/claudecode
```

## Per-Machine Notes

- **`status-line.sh`** — Colors are tuned for Ghostty's synthwave theme. If you use a different terminal/theme, tweak the ANSI true color values in the "Ghostty theme colors" section.
- **`settings.json`** — The `permissions.allow` list is permissive (auto-allows Bash, Read, Write, Edit, WebFetch). Tighten if needed on shared machines.
- **`plugins/known_marketplaces.json`** — The `installLocation` uses `~/.claude/` (portable). The `lastUpdated` timestamp will refresh on first plugin update.

## Not Included

These are machine-specific or ephemeral and don't belong in version control:

- `settings.local.json` — Machine-specific overrides
- `memory/` — Per-project auto-memory
- `projects/` — Session data
- `stats-cache.json` — Usage statistics
- `history.jsonl` — Conversation history
- `agents/` — No custom agents defined (yet)
- `hooks/` — No hooks configured (yet)
