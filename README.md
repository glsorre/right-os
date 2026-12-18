# right-os &nbsp; [![bluebuild build badge](https://github.com/glsorre/right-os/actions/workflows/build.yml/badge.svg)](https://github.com/glsorre/right-os/actions/workflows/build.yml)

See the [BlueBuild docs](https://blue-build.org/how-to/setup/) for quick setup instructions for setting up your own repository based on this template.

After setup, it is recommended you update this README to describe your custom image.

## Installation

> [!WARNING]  
> [This is an experimental feature](https://www.fedoraproject.org/wiki/Changes/OstreeNativeContainerStable), try at your own discretion.

To rebase an existing atomic Fedora installation to the latest build:

- First rebase to the unsigned image, to get the proper signing keys and policies installed:
  ```
  rpm-ostree rebase ostree-unverified-registry:ghcr.io/glsorre/right-os:latest
  ```
- Reboot to complete the rebase:
  ```
  systemctl reboot
  ```
- Then rebase to the signed image, like so:
  ```
  rpm-ostree rebase ostree-image-signed:docker://ghcr.io/glsorre/right-os:latest
  ```
- Reboot again to complete the installation
  ```
  systemctl reboot
  ```

The `latest` tag will automatically point to the latest build. The image tracks the latest Fedora release (`image-version: latest` in `recipe.yml`), so regular updates will also move you to new major Fedora versions.

## Secure Boot

The CachyOS kernel is signed with the right-os Machine Owner Key (MOK). To boot with Secure Boot enabled, enroll the key once:

- Import the key and set a one-time password:
  ```
  ujust enroll-secure-boot-key
  ```
- Reboot. In the blue MokManager screen, choose "Enroll MOK" and enter the password.
- Enable Secure Boot in your firmware settings, then check it with `mokutil --sb-state`.

## ISO

If build on Fedora Atomic, you can generate an offline ISO with the instructions available [here](https://blue-build.org/how-to/generate-iso/#_top). These ISOs cannot unfortunately be distributed on GitHub for free due to large sizes, so for public projects something else has to be used for hosting.

## Verification

These images are signed with [Sigstore](https://www.sigstore.dev/)'s [cosign](https://github.com/sigstore/cosign). You can verify the signature by downloading the `cosign.pub` file from this repo and running the following command:

```bash
cosign verify --key cosign.pub ghcr.io/glsorre/right-os
```
