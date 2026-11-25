#!/usr/bin/env bash

set -oue pipefail

# shortcut: pinned to Google's versioned tarball URLs (no dnf repo exists), bump by hand from https://antigravity.google/download?os=linux
APP_URL="https://storage.googleapis.com/antigravity-public/antigravity-hub/2.35.1-4615540875067392/linux-x64/Antigravity.tar.gz"
IDE_URL="https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/2.8.0-6733682917113856/linux-x64/Antigravity%20IDE.tar.gz"

# /opt is /var/opt on atomic images, so install under /usr/lib
mkdir -p /usr/lib/antigravity /usr/lib/antigravity-ide
curl -fsSL "$APP_URL" | tar xz --strip-components=1 -C /usr/lib/antigravity
curl -fsSL "$IDE_URL" | tar xz --strip-components=1 -C /usr/lib/antigravity-ide
chmod 4755 /usr/lib/antigravity/chrome-sandbox /usr/lib/antigravity-ide/chrome-sandbox
ln -sf /usr/lib/antigravity/antigravity /usr/bin/antigravity
ln -sf /usr/lib/antigravity-ide/bin/antigravity-ide /usr/bin/antigravity-ide
cp /usr/lib/antigravity-ide/resources/app/resources/linux/code.png /usr/share/pixmaps/antigravity-ide.png
