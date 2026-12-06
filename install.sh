#!/bin/sh
# Install pi config from this repo on macOS or Linux.
# Idempotent; anything replaced is backed up as <path>.backup-YYYYMMDDHHMMSS.
# Preference files are copied because pi rewrites them at runtime; the custom
# themes directory is symlinked. Secrets and credentials are never installed.
# Requires pi (>= 1.0.0) on PATH.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
pi_home=${PI_HOME:-$HOME/.pi}

backup() { # backup <path> — move anything that exists out of the way
  if [ -e "$1" ] || [ -L "$1" ]; then
    mv "$1" "$1.backup-$(date +%Y%m%d%H%M%S)"
    echo "backed up $1 -> $1.backup-*"
  fi
}

copy() { # copy <source> <dest>
  if [ -f "$2" ] && [ ! -L "$2" ] && cmp -s "$1" "$2"; then return 0; fi
  backup "$2"
  mkdir -p "$(dirname "$2")"
  cp "$1" "$2"
  echo "copied $2 <- $1"
}

link() { # link <source> <dest>
  if [ "$(readlink "$2" 2>/dev/null || true)" = "$1" ]; then return 0; fi
  backup "$2"
  mkdir -p "$(dirname "$2")"
  ln -sfn "$1" "$2"
  echo "linked $2 -> $1"
}

need() { command -v "$1" >/dev/null 2>&1 || fail "missing '$1'"; }
fail() { echo "error: $*" >&2; exit 1; }
note() { echo "note: $*"; }

echo "== checking requirements =="
need pi
need sh

ver=$(pi --version 2>/dev/null | head -n1)
case $ver in
  ''|*[!0-9.]*) note "could not parse pi version '${ver:-unknown}'" ;;
  *)
    major=${ver%%.*}
    rest=${ver#*.}
    minor=${rest%%.*}
    case $major$minor in
      ''|*[!0-9]*) note "could not parse pi version '$ver'" ;;
      *)
        if [ "$major" -lt 1 ]; then
          fail "pi $ver is too old; need >= 1.0.0"
        fi
        ;;
    esac
    ;;
esac

echo "== config =="
mkdir -p "$pi_home/agent"

copy "$here/free.json" "$pi_home/free.json"
copy "$here/agent/settings.json" "$pi_home/agent/settings.json"
copy "$here/agent/advisor.json" "$pi_home/agent/advisor.json"
copy "$here/agent/model-picker-favorites.json" "$pi_home/agent/model-picker-favorites.json"
copy "$here/agent/extensions/pi-recap/state/blacklist.json" \
     "$pi_home/agent/extensions/pi-recap/state/blacklist.json"

link "$here/agent/themes" "$pi_home/agent/themes"

chmod 600 "$pi_home/free.json"

echo "== intentionally NOT installed (secrets / runtime state) =="
note "auth.json        — pi OAuth tokens; sign in to pi again on the new machine"
note "mcp-auth.json    — MCP OAuth tokens; created locally by 'pi mcp login'"
note "mcp.json         — MCP servers and API keys; add your own"
note "sessions/        — per-project conversation state (not portable)"
note "pi-sessions/, web-search-cache/, pi-pretty/, pi-simple-team/, pi-subagents/, pi-web-access/ — runtime caches"
note "bin/, install/, npm/ — managed by the pi installer itself"
note "Preference files are copies, not symlinks, because pi rewrites them."
note "Edits in ~/.pi stay local; copy them into this repo before re-running."

echo "== validating =="
for f in free.json agent/settings.json agent/advisor.json \
         agent/model-picker-favorites.json \
         agent/extensions/pi-recap/state/blacklist.json; do
  python3 -m json.tool "$here/$f" >/dev/null || fail "invalid JSON: $f"
done
echo "JSON OK"
pi --version >/dev/null && echo "pi OK ($ver)"

echo
echo "done. Next steps:"
echo "  1. Run 'pi' and sign in (recreates ~/.pi/agent/auth.json)."
echo "  2. Add your MCP servers/keys to ~/.pi/agent/mcp.json."
echo "  3. After 'git pull', re-run this script to pick up updated preferences."
