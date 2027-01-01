#!/bin/sh
# Crewdesk server for macOS and Linux. Downloads the newest release into ~/crewdesk (or $CREWDESK_DIR).
# Run it again to update: tickets, people and the join code are kept.
#   curl -fsSL https://raw.githubusercontent.com/akash-electron/crewdesk-releases/main/install.sh | sh
set -e
REL="https://github.com/akash-electron/crewdesk-releases/releases/latest/download"
DIR="${CREWDESK_DIR:-$HOME/crewdesk}"

command -v node >/dev/null 2>&1 || { echo "Crewdesk needs Node.js 20 or newer: https://nodejs.org"; exit 1; }
[ "$(node -p 'process.versions.node.split(".")[0]')" -ge 20 ] || { echo "Crewdesk needs Node.js 20 or newer (you have $(node -v))."; exit 1; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo "Downloading Crewdesk..."
curl -fsSL "$REL/crewdesk-server.zip" -o "$tmp/crewdesk-server.zip"
curl -fsSL "$REL/SHA256SUMS.txt" -o "$tmp/SHA256SUMS.txt"
want=$(grep ' crewdesk-server.zip$' "$tmp/SHA256SUMS.txt" | cut -d' ' -f1)
if command -v sha256sum >/dev/null 2>&1; then got=$(sha256sum "$tmp/crewdesk-server.zip" | cut -d' ' -f1); else got=$(shasum -a 256 "$tmp/crewdesk-server.zip" | cut -d' ' -f1); fi
[ -n "$want" ] && [ "$want" = "$got" ] || { echo "The download doesn't match its checksum. Nothing was changed."; exit 1; }

if command -v unzip >/dev/null 2>&1; then unzip -q "$tmp/crewdesk-server.zip" -d "$tmp"; else python3 -m zipfile -e "$tmp/crewdesk-server.zip" "$tmp"; fi
mkdir -p "$DIR"
cp -R "$tmp/crewdesk-server/." "$DIR/"
echo ""
echo "Crewdesk $(node -p "require('$DIR/package.json').version") is in $DIR"

# A link that works from anywhere (Tailscale Funnel). Only this computer needs Tailscale; on the office Wi-Fi
# apps and Claude use the office address, elsewhere this link, switching by themselves. Crewdesk finds the link itself.
PORT="${PORT:-4000}"
ask() { (: < /dev/tty) 2>/dev/null || return 1; printf "%s [Y/n] " "$1"; read -r a < /dev/tty || return 1; case "$a" in [nN]*) return 1;; esac; }
TS=$(command -v tailscale || true)
[ -z "$TS" ] && [ -x /Applications/Tailscale.app/Contents/MacOS/Tailscale ] && TS=/Applications/Tailscale.app/Contents/MacOS/Tailscale
if [ -z "$TS" ] && [ "${CREWDESK_TAILSCALE:-ask}" != "no" ] && ask "Install Tailscale so your team can use Crewdesk from anywhere, not only on the office Wi-Fi?"; then
  if [ "$(uname)" = "Darwin" ]; then
    if command -v brew >/dev/null 2>&1; then brew install --cask tailscale && open -a Tailscale && TS=/Applications/Tailscale.app/Contents/MacOS/Tailscale
    else echo "Get Tailscale from the Mac App Store or https://tailscale.com/download, sign in, then run this again."; fi
  else
    curl -fsSL https://tailscale.com/install.sh | sh && TS=$(command -v tailscale || true)
  fi
fi
if [ -n "$TS" ]; then
  SUDO=""; [ "$(uname)" != "Darwin" ] && [ "$(id -u)" != 0 ] && SUDO=sudo
  if ! "$TS" status >/dev/null 2>&1; then
    echo "Sign in to Tailscale (use the account your team will share):"
    if [ "$(uname)" = "Darwin" ]; then open -a Tailscale; echo "Sign in from the Tailscale icon in the menu bar, then run this again for the link."; else $SUDO "$TS" up; fi
  fi
  if "$TS" status >/dev/null 2>&1 && ask "Turn on a public https link for Crewdesk (Tailscale Funnel)? Everything still needs a token or the join code."; then
    echo "If Tailscale shows a link to allow Funnel, open it; this carries on by itself."
    if $SUDO "$TS" funnel --bg "$PORT"; then echo "Link is on. Crewdesk finds it by itself a few seconds after it starts."
    else echo "Funnel didn't turn on. Crewdesk still works on the office Wi-Fi; run: $TS funnel --bg $PORT"; fi
  fi
else
  echo "Office Wi-Fi only for now. For a link that works from anywhere: install Tailscale, sign in, and run: tailscale funnel --bg $PORT"
fi

echo ""
echo "Start it:   cd \"$DIR\" && OWNER_NAME=\"Your Name\" node server.js"
echo "After that, owners can update it from the dashboard."
