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
echo "Start it:   cd \"$DIR\" && OWNER_NAME=\"Your Name\" node server.js"
echo "After that, owners can update it from the dashboard."
