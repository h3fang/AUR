#!/bin/bash

set -eu

sudo sed -i '/^CFLAGS=/ s/-march=x86-64 -mtune=generic/-march='"${INPUT_ARCH}"'/' /etc/makepkg.conf
sudo sed -i '/^options=(/ s/\bdebug\b/!debug/' /etc/makepkg.conf
sudo sed -i 's/#MAKEFLAGS="-j2"/MAKEFLAGS="-j$(nproc)"/' /etc/makepkg.conf

# Keep .git owned by the runner so actions/checkout can clean up after the job.
# Only the package directory and artifact directory need to be writable by builder.
sudo chown -R builder /github/home "/github/workspace/${INPUT_PKG}"
sudo mkdir -p /github/workspace/pkgs
sudo chown builder /github/workspace/pkgs

cd "${INPUT_PKG}"
echo "Running makepkg with $PWD/PKGBUILD"
makepkg -fs --noconfirm
mv -- *.pkg.tar.zst ../pkgs/
