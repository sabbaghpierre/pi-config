# pi config

Reproducible dotfiles for the pi (https://github.com/earendil-works/pi-coding-agent) CLI agent.

## What's in this repo

- `free.json` — provider API keys (keep empty; keys belong on each machine) + model-preference flags (`free_only`, `show_paid`, …)
- `agent/settings.json` — packages, theme, keyless default model, thinking level, verbosity, …
- `agent/advisor.json` — advisor / executor model preferences
- `agent/model-picker-favorites.json` — favorited models
- `agent/extensions/pi-recap/state/blacklist.json` — shared pi-recap blacklist
- `agent/themes/` — custom themes directory (symlinked; currently empty)
- `install.sh` — idempotent installer

## Usage on a new machine

```sh
# 1. Install pi first (https://github.com/earendil-works/pi-coding-agent),
#    then make sure `pi` is on PATH.

# 2. Clone this repo somewhere (e.g. ~/Projects/pi-config) and run:
sh ~/Projects/pi-config/install.sh
```

`install.sh` **copies** the preference files into `~/.pi` and **symlinks** only
the custom themes directory. Copies are used because pi rewrites those files at
runtime; symlinking them would let each machine mutate this repo (and leak
credentials) on every session. The script is idempotent and safe to re-run;
anything it replaces is backed up as `<path>.backup-YYYYMMDDHHMMSS`.

Edits made in `~/.pi` stay local. To keep a change, copy it back into this repo
first, then commit. After `git pull`, re-run `install.sh` to apply the repo
version. Re-run it also if you move or rename the clone.

Defaults use pi-free's keyless `llm7/default` model so a fresh machine works
before any sign-in. Sign in to your own providers afterwards to get other models.

## What is intentionally NOT installed

| File / dir | Why |
|---|---|
| `~/.pi/agent/auth.json` | pi OAuth tokens — sign in to pi again on the new machine |
| `~/.pi/agent/mcp-auth.json` | MCP OAuth tokens — created locally by `pi mcp login` |
| `~/.pi/agent/mcp.json` | MCP servers and API keys — add your own |
| `sessions/`, `pi-sessions/`, caches, logs | Runtime state, not portable |
| `bin/`, `install/`, `npm/` | Managed by the pi installer itself |

After `install.sh`:

1. Run `pi` and sign in (recreates `auth.json`).
2. Add your MCP servers/keys to `~/.pi/agent/mcp.json`.

## Requirements

- `pi >= 1.0.0` on `PATH`
- `python3` (JSON validation, used internally)
- macOS or Linux

## Updating

Pull the repo and re-run `install.sh`. Files that differ from the repo are
replaced, with a backup of the old version. Unchanged files are left alone.
