#!/usr/bin/env bash
set -oue pipefail

# The dnf module replaces the Fedora kernel with CachyOS right after this, so don't spend a minute upgrading it.
dnf upgrade -y --refresh --exclude=kernel,kernel-core,kernel-modules,kernel-modules-core,kernel-modules-extra
