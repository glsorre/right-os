#!/usr/bin/env bash

set -oue pipefail

# shortcut: pinned to Kiro's versioned tarball URL (no dnf repo or latest alias exists), bump by hand from https://kiro.dev/downloads/ide/
URL="https://prod.download.desktop.kiro.dev/releases/stable/linux-x64/signed/1.4.154/tar/kiro-ide-1.4.154-stable-linux-x64.tar.gz"

# /opt is /var/opt on atomic images, so install under /usr/lib
mkdir -p /usr/lib/kiro
curl -fsSL "$URL" | tar xz --strip-components=1 -C /usr/lib/kiro
chmod 4755 /usr/lib/kiro/chrome-sandbox
ln -sf /usr/lib/kiro/bin/kiro /usr/bin/kiro
cp /usr/lib/kiro/resources/app/resources/linux/code.png /usr/share/pixmaps/kiro.png
# register the kiro:// handler used by the sign-in callback
update-desktop-database /usr/share/applications
