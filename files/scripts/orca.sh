#!/usr/bin/env bash

set -oue pipefail

# Orca ships only a versioned .rpm (no dnf repo), and it installs to /opt, which is /var/opt on atomic images,
# so unpack the official payload and relocate it under /usr/lib.
# shortcut: no checksum is published for the rpm, trusting GitHub over HTTPS; verify if upstream starts signing.
TAG=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/stablyai/orca/releases/latest | sed 's#.*/tag/##')
URL="https://github.com/stablyai/orca/releases/download/$TAG/orca-ide-${TAG#v}.x86_64.rpm"

# Requires of the rpm (Xvfb/xdotool/xclip back its headless agent browser).
dnf install -y cpio alsa-lib at-spi2-core gtk3 libnotify libsecret libuuid libXScrnSaver libXtst mesa-libgbm nss \
  python3 python3-gobject xclip xdg-utils xdotool xorg-x11-server-Xvfb

TMP=$(mktemp -d)
curl -fsSL -o "$TMP/orca.rpm" "$URL"
(cd "$TMP" && rpm2cpio orca.rpm | cpio -idm --quiet)
mv "$TMP/opt/Orca" /usr/lib/orca
cp -r "$TMP/usr/share/." /usr/share/
rm -rf "$TMP"

# postinst steps, pointed at the new location.
chmod 4755 /usr/lib/orca/chrome-sandbox
ln -sf /usr/lib/orca/resources/bin/orca-ide /usr/bin/orca-ide
sed -i 's#^Exec=/opt/Orca/#Exec=/usr/lib/orca/#' /usr/share/applications/orca-ide.desktop
# register the orca:// handler
update-desktop-database /usr/share/applications
