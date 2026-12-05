#!/usr/bin/env bash

set -oue pipefail

# Anthropic ships Linux builds only as a .deb in its apt repo, so unpack the official payload into /usr.
# shortcut: trusts the Packages index over HTTPS without checking the InRelease GPG signature, add gpgv if supply-chain pinning matters.
REPO="https://downloads.claude.ai/claude-desktop/apt/stable"
# Newest build is the last claude-desktop stanza in the index.
STANZA=$(curl -fsSL "$REPO/dists/stable/main/binary-amd64/Packages" | awk -v RS= '/^Package: claude-desktop\n/{s=$0} END{print s}')
FILE=$(sed -n 's/^Filename: //p' <<<"$STANZA")
SHA=$(sed -n 's/^SHA256: //p' <<<"$STANZA")

dnf install -y binutils gtk3 libnotify libsecret libXtst mesa-libgbm nss pipewire-libs xdg-utils

TMP=$(mktemp -d)
curl -fsSL -o "$TMP/claude.deb" "$REPO/$FILE"
echo "$SHA  $TMP/claude.deb" | sha256sum -c -
# Only take usr/: the deb's AppArmor/apt bits are Debian-only.
(cd "$TMP" && ar x claude.deb data.tar.xz) && tar xJf "$TMP/data.tar.xz" -C / ./usr
rm -rf "$TMP"

chmod 4755 /usr/lib/claude-desktop/chrome-sandbox
# postinst step: register the .mcpb/.skill MIME types.
install -Dm644 /usr/lib/claude-desktop/resources/linux-mime/com.anthropic.Claude.xml /usr/share/mime/packages/com.anthropic.Claude.xml
update-mime-database /usr/share/mime
