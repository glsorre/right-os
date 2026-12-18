#!/usr/bin/env bash

set -oue pipefail

# Kiro has no dnf repo, but its update feed gives the current tarball URL; it changes with each release.
FEED="https://prod.download.desktop.kiro.dev/stable/metadata-linux-x64-stable.json"
URL=$(curl -fsSL "$FEED" | grep -o '"url":"[^"]*\.tar\.gz"' | cut -d'"' -f4)

# /opt is /var/opt on atomic images, so install under /usr/lib
mkdir -p /usr/lib/kiro
curl -fsSL "$URL" | tar xz --strip-components=1 -C /usr/lib/kiro
chmod 4755 /usr/lib/kiro/chrome-sandbox
ln -sf /usr/lib/kiro/bin/kiro /usr/bin/kiro
cp /usr/lib/kiro/resources/app/resources/linux/code.png /usr/share/pixmaps/kiro.png
# register the kiro:// handler used by the sign-in callback
update-desktop-database /usr/share/applications
