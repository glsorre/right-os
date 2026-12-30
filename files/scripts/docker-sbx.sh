#!/usr/bin/env bash

set -oue pipefail

# Docker Sandboxes (sbx) runs each sandbox in its own KVM microVM with its own Docker daemon, so the host keeps podman.
# Docker's Fedora repo doesn't carry it; the only rpm is the Rocky 8 one on GitHub (Docker supports just Ubuntu on Linux).
BASE="https://github.com/docker/sbx-releases/releases/latest/download"
RPM="DockerSandboxes-linux-amd64-rockylinux8.rpm"
# The release manifest lists the sha256 of each artifact.
SHA=$(curl -fsSL --retry 5 "$BASE/DockerSandboxes-linux-amd64.build.json" | grep -A2 "\"name\": \"$RPM\"" | sed -n 's/.*"sha256": "\([0-9a-f]*\)".*/\1/p')

TMP=$(mktemp -d)
curl -fsSL --retry 5 -o "$TMP/$RPM" "$BASE/$RPM"
echo "$SHA  $TMP/$RPM" | sha256sum -c -
dnf install -y "$TMP/$RPM"
rm -rf "$TMP"
