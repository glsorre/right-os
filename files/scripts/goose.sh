#!/usr/bin/env bash

set -oue pipefail

# Goose has no dnf repo, only a versioned .rpm on GitHub; it installs under /usr/lib, so dnf can take it as is.
# shortcut: the rpm is unsigned, trusting GitHub over HTTPS; verify if upstream starts signing.
TAG=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/aaif-goose/goose/releases/latest | sed 's#.*/tag/##')
dnf install -y "https://github.com/aaif-goose/goose/releases/download/$TAG/Goose-${TAG#v}-1.x86_64.rpm"

chmod 4755 /usr/lib/Goose/chrome-sandbox
# the app bundles the CLI, put it on the PATH
ln -sf /usr/lib/Goose/resources/bin/goose /usr/bin/goose
