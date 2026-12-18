#!/usr/bin/env bash

set -oue pipefail

# The .rpm installs into /opt (which is /var/opt on atomic images), so unpack it and relocate to /usr/lib instead.
URL="https://download.crew.kiro.dev/desktop/stable/latest/KiroCrew-x86_64.rpm"

# The rpm's Requires, plus cpio to unpack it.
dnf install -y cpio alsa-lib at-spi2-core gtk3 libXScrnSaver libXtst libnotify libsecret libuuid lsof mesa-libgbm nss xdg-utils

TMP=$(mktemp -d)
curl -fsSL -o "$TMP/kirocrew.rpm" "$URL"
(cd "$TMP" && rpm2cpio kirocrew.rpm | cpio -idm --quiet)
mv "$TMP/opt/KiroCrew" /usr/lib/kirocrew
cp -r "$TMP/usr/share/." /usr/share/
rm -rf "$TMP"

# postinst steps, pointed at /usr/lib/kirocrew
sed -i 's|/opt/KiroCrew/|/usr/lib/kirocrew/|' /usr/share/applications/kirocrew-desktop.desktop
chmod 4755 /usr/lib/kirocrew/chrome-sandbox
ln -sf /usr/lib/kirocrew/kirocrew-desktop /usr/bin/kirocrew-desktop

# ostree zeroes mtimes, so the app's per-user bytecode cache (~/.kiro/crew/cache/pycache) can go stale across
# updates; make the launcher use the bundled, hash-checked bytecode instead. The grep fails the build if the patch stops applying.
LAUNCHER=/usr/lib/kirocrew/resources/backend-dist/kirocrew-backend/bin/kirocrew
sed -i 's|^exec "\$DIR/python3.12"|export PYTHONPYCACHEPREFIX= PYTHONDONTWRITEBYTECODE=1\n&|' "$LAUNCHER"
grep -q '^export PYTHONPYCACHEPREFIX=' "$LAUNCHER"

# register the kirocrew:// handler
update-desktop-database /usr/share/applications
