#!/bin/bash
# Builds all images. Needs inputs/ubuntu-root.tar.gz and inputs/rescue-root.tar, see 00-make-inputs.sh.
set -e; d=$(cd "$(dirname "$0")" && pwd); . "$d/env.sh"
for f in ubuntu-root.tar.gz rescue-root.tar; do [ -f "$DATA/inputs/$f" ] || { echo "Missing $DATA/inputs/$f" >&2; exit 1; }; done
for s in 10-fetch-kernel 20-device-tree 30-charge-module 40-boot-images 50-root-image; do echo "== $s"; bash "$d/$s.sh"; done
cd "$DATA/images"; sha256sum citrus-boot.img citrus-rescue.img citrus-rootfs.simg | tee SHA256SUMS
