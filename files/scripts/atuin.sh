#!/usr/bin/env bash

set -oue pipefail

# Fedora's atuin lags far behind and upstream has no rpm for the CLI, so use its installer (it verifies the sha256).
# Unmanaged mode installs straight into the given directory: no shell profile edits, no self-update.
INSTALLER=$(curl --proto '=https' --tlsv1.2 -fsSL --retry 5 https://github.com/atuinsh/atuin/releases/latest/download/atuin-installer.sh)
ATUIN_UNMANAGED_INSTALL=/usr/bin sh -c "$INSTALLER"

# fail the build if the binary is missing or doesn't run
/usr/bin/atuin --version
